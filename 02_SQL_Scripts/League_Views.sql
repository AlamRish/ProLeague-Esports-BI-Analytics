use proleague;


-- =============================================================
-- 1: vw_team_roster_summary
-- Shows each team's active roster with captain info and win rate
-- =============================================================

create or replace view  vw_team_roster_summary as
select
    t.team_id,
    t.team_name,
    t.team_tier,
    t.current_game,
    t.status as team_status,
    t.state,
    count(tpm.player_id) as active_players_count,
    t.captain_player_id,
    pp_cap.gaming_id as captain_gaming_id,
    t.team_statistics_wins,
    t.team_statistics_losses,
    (t.team_statistics_wins + t.team_statistics_losses) as total_matches_played,
    round(
        t.team_statistics_wins * 100.0 / nullif(t.team_statistics_wins + t.team_statistics_losses, 0),
    2) as win_rate_percent,
    t.created_date
from teams t
left join team_player_map tpm
    on t.team_id = tpm.team_id and tpm.is_active = 1
left join player_profiles pp_cap
    on t.captain_player_id = pp_cap.player_id
group by
    t.team_id, t.team_name, t.team_tier, t.current_game, t.status,
    t.state, t.captain_player_id, pp_cap.gaming_id,
    t.team_statistics_wins, t.team_statistics_losses, t.created_date;


-- =============================================================
-- 2: vw_match_results
-- Full match details with team names, tournament, and winner
-- =============================================================

create or replace view vw_match_results as
select
    m.match_id,
    tr.create_tournament_name as tournament_name,
    tr.game_title,
    m.game_mode,
    m.match_type,
    m.match_status,
    m.scheduled_ts,
    ta.team_name as team_a_name,
    ta.team_tier as team_a_tier,
    tb.team_name as team_b_name,
    tb.team_tier as team_b_tier,
    tw.team_name as winning_team_name,
    m.latency_optimization_ms,
    m.network_provider,
    m.server_region,
    m.queue_management_status,
    m.queue_management_wait_seconds
from matches m
inner join tournaments tr on m.tournament_id = tr.tournament_id
inner join teams ta on m.team_a_id = ta.team_id
inner join teams tb on m.team_b_id = tb.team_id
left join teams tw on m.winning_team_id = tw.team_id;


-- =============================================================
-- 3: vw_player_performance
-- 360-degree player view with profile + match stats + win rate
-- =============================================================

create or replace view vw_player_performance as
select
    pp.player_id,
    concat(u.first_name, ' ', u.last_name) as player_full_name,
    pp.gaming_id,
    u.user_registration_email as email,
    pp.primary_game,
    pp.skill_rating,
    pp.ranking_tier,
    pp.play_style,
    pp.match_history_total_matches as total_matches,
    pp.match_history_total_wins as total_wins,
    pp.match_history_total_losses as total_losses,
    round(
        pp.match_history_total_wins * 100.0 / nullif(pp.match_history_total_matches, 0),
    2) as win_rate_percent,
    pp.statistics_kd_ratio as kd_ratio,
    pp.statistics_avg_score as avg_score,
    pp.statistics_mvp_count as mvp_count,
    pp.achievements,
    u.account_status,
    u.user_role,
    u.state,
    u.country,
    u.registration_date
from player_profiles pp
inner join users u on pp.user_id = u.user_id;


-- =============================================================
-- 4: vw_tournament_revenue
-- Revenue per tournament: entry fees + GST + sponsorship + ads
-- =============================================================

create or replace view vw_tournament_revenue as
select
    tr.tournament_id,
    tr.create_tournament_name as tournament_name,
    tr.game_title,
    tr.region,
    tr.event_mode,
    tr.set_rules_format,
    tr.entry_fee_per_player_inr,
    tr.prize_pool_setup_inr,
    tr.registration_management_status,
    tr.max_participants,
    coalesce(pay.successful_payments, 0) as successful_payments,
    coalesce(pay.total_entry_revenue, 0) as total_entry_revenue_inr,
    coalesce(pay.total_gst_collected, 0) as total_gst_collected_inr,
    coalesce(pay.total_amount_collected, 0) as total_amount_collected_inr,
    coalesce(spon.campaign_count, 0) as sponsorship_campaigns,
    coalesce(spon.total_sponsorship_revenue, 0) as sponsorship_revenue_inr,
    coalesce(spon.total_ad_revenue, 0) as ad_revenue_inr,
    coalesce(pay.total_amount_collected, 0) + coalesce(spon.total_sponsorship_revenue, 0) + coalesce(spon.total_ad_revenue, 0)
        as grand_total_revenue_inr
from tournaments tr
left join (
    select
        tournament_id,
        count(*) as successful_payments,
        sum(base_amount_calculated_inr) as total_entry_revenue,
        sum(tax_calculation_gst_inr) as total_gst_collected,
        sum(payment_processing_total_amount_inr) as total_amount_collected
    from payments
    where transaction_history_status = 'Success'
    group by tournament_id
) pay on tr.tournament_id = pay.tournament_id
left join (
    select
        tournament_id,
        count(*) as campaign_count,
        sum(sponsorship_revenue_inr) as total_sponsorship_revenue,
        sum(ad_revenue_inr) as total_ad_revenue
    from sponsorship_campaigns
    group by tournament_id
) spon on tr.tournament_id = spon.tournament_id;


-- =============================================================
-- 5: vw_anticheat_dashboard
-- Fraud cases with player details, match info, risk level
-- =============================================================

create or replace view vw_anticheat_dashboard as
select
    ac.case_id,
    ac.detected_ts,
    ac.case_status,
    pp.gaming_id as player_gaming_id,
    concat(u.first_name, ' ', u.last_name) as player_name,
    pp.primary_game,
    ac.real_time_cheat_detection_type as detection_type,
    ac.behavior_monitoring_risk_score as risk_score,
    ac.device_type,
    ac.device_verification,
    ac.ban_management_action as ban_action,
    ac.fair_play_system_flag,
    m.match_id,
    m.game_mode,
    m.match_status,
    tr.create_tournament_name as tournament_name,
    case
        when ac.behavior_monitoring_risk_score >= 80 then 'Critical'
        when ac.behavior_monitoring_risk_score >= 50 then 'High'
        when ac.behavior_monitoring_risk_score >= 25 then 'Medium'
        else 'Low'
    end as calculated_risk_level
from anticheat_cases ac
inner join player_profiles pp on ac.player_id = pp.player_id
inner join users u on pp.user_id = u.user_id
left join matches m on ac.match_id = m.match_id
left join tournaments tr on m.tournament_id = tr.tournament_id;


-- =============================================================
-- 6: vw_livestream_analytics
-- Streaming performance with match and tournament context
-- =============================================================

create or replace view  vw_livestream_analytics as
select
    ls.stream_id,
    ls.stream_platform,
    ls.stream_status,
    ls.stream_start_ts,
    ls.video_streaming_peak_viewers as peak_viewers,
    ls.spectator_chat_messages as chat_messages,
    ls.watch_minutes,
    ls.match_recording_available,
    ls.stream_session_id,
    m.match_id,
    m.game_mode,
    m.match_status,
    m.match_type,
    ta.team_name as team_a_name,
    tb.team_name as team_b_name,
    tw.team_name as winning_team_name,
    tr.create_tournament_name as tournament_name,
    tr.game_title,
    case
        when ls.video_streaming_peak_viewers >= 50000 then 'Viral'
        when ls.video_streaming_peak_viewers >= 20000 then 'Trending'
        when ls.video_streaming_peak_viewers >= 5000 then 'Popular'
        else 'Standard'
    end as stream_tier
from livestreams ls
inner join matches m on ls.match_id = m.match_id
inner join teams ta on m.team_a_id = ta.team_id
inner join teams tb on m.team_b_id = tb.team_id
left join teams tw on m.winning_team_id = tw.team_id
inner join tournaments tr on ls.tournament_id = tr.tournament_id;


-- =============================================================
-- 7: vw_payment_summary
-- Detailed payment view with user info and GST breakdown
-- =============================================================

create or replace view vw_payment_summary as
select
    p.payment_id,
    concat(u.first_name, ' ', u.last_name) as payer_name,
    u.user_registration_email as payer_email,
    tr.create_tournament_name as tournament_name,
    t.team_name,
    p.payment_type,
    p.game_mode,
    p.players_count_applied,
    p.entry_fee_per_player_inr,
    p.base_amount_calculated_inr,
    p.tax_calculation_gst_inr,
    p.payment_processing_total_amount_inr as total_amount_inr,
    round(
        p.tax_calculation_gst_inr * 100.0 / nullif(p.base_amount_calculated_inr, 0),
    2) as effective_gst_percent,
    p.wallet_management_method,
    p.wallet_management_txn_type as txn_type,
    p.transaction_history_status as txn_status,
    p.transaction_history_ts as txn_timestamp,
    p.payment_gateway,
    p.revenue_category
from payments p
inner join users u on p.user_id = u.user_id
left join tournaments tr on p.tournament_id = tr.tournament_id
left join teams t on p.team_id = t.team_id;


-- =============================================================
-- 8: vw_user_activity_overview
-- User engagement: profile + teams + payments + notifications
-- =============================================================

create or replace view vw_user_activity_overview as
select
    u.user_id,
    concat(u.first_name, ' ', u.last_name) as full_name,
    u.user_registration_email as email,
    u.user_role,
    u.account_status,
    u.state,
    u.country,
    u.registration_date,
    u.last_login_ts,
    datediff(curdate(), u.registration_date) as days_since_registration,
    case when pp.player_id is not null then 'Yes' else 'No' end as has_player_profile,
    pp.gaming_id,
    pp.primary_game,
    pp.ranking_tier,
    pp.skill_rating,
    coalesce(tpm_agg.teams_joined, 0) as active_teams_joined,
    coalesce(pay_agg.total_payments, 0) as total_payments,
    coalesce(pay_agg.successful_payments, 0) as successful_payments,
    coalesce(pay_agg.total_spent_inr, 0) as total_spent_inr,
    coalesce(notif_agg.notifications_count, 0) as notifications_received
from users u
left join player_profiles pp on u.user_id = pp.user_id
left join (
    select tpm.player_id, count(distinct tpm.team_id) as teams_joined
    from team_player_map tpm
    where tpm.is_active = 1
    group by tpm.player_id
) tpm_agg on pp.player_id = tpm_agg.player_id
left join (
    select user_id,
           count(*) as total_payments,
           sum(case when transaction_history_status = 'Success' then 1 else 0 end) as successful_payments,
           sum(case when transaction_history_status = 'Success' then payment_processing_total_amount_inr else 0 end) as total_spent_inr
    from payments
    group by user_id
) pay_agg on u.user_id = pay_agg.user_id
left join (
    select user_id, count(*) as notifications_count
    from notifications
    group by user_id
) notif_agg on u.user_id = notif_agg.user_id;


-- =============================================================
-- 9: vw_leaderboard_rankings
-- Player & team rankings with season and game context
-- =============================================================

create or replace view vw_leaderboard_rankings as
select
    lb.leaderboard_id,
    lb.season_name,
    lb.game_title,
    lb.region,
    pp.gaming_id as player_gaming_id,
    concat(u.first_name, ' ', u.last_name) as player_name,
    pp.primary_game,
    pp.ranking_tier,
    pp.skill_rating,
    pp.play_style,
    t.team_name,
    t.team_tier,
    lb.global_rankings,
    lb.regional_rankings,
    lb.season_rankings,
    lb.team_rankings,
    lb.player_statistics_kd_ratio as kd_ratio,
    lb.player_statistics_total_points as total_points,
    pp.statistics_mvp_count as mvp_count,
    pp.match_history_total_matches as total_matches,
    pp.match_history_total_wins as total_wins,
    round(
        pp.match_history_total_wins * 100.0 / nullif(pp.match_history_total_matches, 0),
    2) as win_rate_percent
from leaderboard lb
inner join player_profiles pp on lb.player_id = pp.player_id
inner join users u on pp.user_id = u.user_id
left join teams t on lb.team_id = t.team_id;


-- =============================================================
-- 10: vw_notification_delivery
-- Notification delivery stats by type, channel, and status
-- =============================================================

create or replace view  vw_notification_delivery as
select
    n.notification_id,
    concat(u.first_name, ' ', u.last_name) as user_name,
    u.user_registration_email as user_email,
    u.user_role,
    n.notification_type,
    n.channel,
    n.priority,
    n.delivery_status,
    n.sent_ts,
    n.match_reminders,
    n.tournament_updates,
    n.results_notification,
    n.system_alerts,
    tr.create_tournament_name as related_tournament,
    m.match_id as related_match_id,
    m.match_status as related_match_status,
    case
        when n.delivery_status = 'Opened' then 'Engaged'
        when n.delivery_status = 'Delivered' then 'Received'
        when n.delivery_status = 'Sent' then 'In Transit'
        when n.delivery_status = 'Failed' then 'Failed'
        else 'Unknown'
    end as engagement_level
from notifications n
inner join users u on n.user_id = u.user_id
left join tournaments tr on n.related_tournament_id = tr.tournament_id
left join matches m on n.related_match_id = m.match_id;


-- =============================================================
--  11: vw_admin_daily_metrics
-- Daily platform KPIs with revenue breakdown and growth
-- =============================================================

create or replace view vw_admin_daily_metrics as
select
    ad.admin_dashboard_id,
    ad.report_date,
    dayname(ad.report_date) as day_of_week,
    month(ad.report_date) as report_month,
    year(ad.report_date) as report_year,
    ad.user_management_total_users as total_users,
    ad.platform_analytics_daily_active_users as dau,
    round(
        ad.platform_analytics_daily_active_users * 100.0 / nullif(ad.user_management_total_users, 0),
    2) as dau_percent,
    ad.tournament_control_total_tournaments as total_tournaments,
    ad.platform_analytics_live_viewers as live_viewers,
    ad.payment_entry_fee_revenue_inr as entry_fee_revenue,
    ad.platform_commission_inr as commission_revenue,
    ad.sponsorship_revenue_inr,
    ad.ad_revenue_inr,
    ad.revenue_tracking_total_inr as total_revenue,
    round(
        ad.platform_commission_inr * 100.0 / nullif(ad.revenue_tracking_total_inr, 0),
    2) as commission_share_percent,
    ad.fraud_detection_cases,
    ad.fraud_detection_risk_level,
    ad.page_views,
    ad.disputes_count,
    round(ad.page_views * 1.0 / nullif(ad.platform_analytics_daily_active_users, 0), 2) as pages_per_user,
    case
        when ad.fraud_detection_risk_level = 'High' and ad.fraud_detection_cases > 5 then 'Needs Attention'
        when ad.fraud_detection_risk_level = 'Medium' then 'Monitor'
        else 'Normal'
    end as platform_health_status
from admin_dashboard_daily ad;


-- =============================================================
-- 12: vw_sponsorship_roi
-- Campaign ROI analysis with cost-per-click and conversion rate
-- =============================================================

create or replace view vw_sponsorship_roi as
select
    sc.campaign_id,
    tr.create_tournament_name as tournament_name,
    tr.game_title,
    tr.region,
    sc.brand_partnerships_sponsor_name as sponsor_name,
    sc.brand_partnerships_tier as sponsor_tier,
    sc.ad_campaigns_type as campaign_type,
    sc.sponsor_banners_placement as placement,
    sc.promotion_management_offer_type as offer_type,
    sc.campaign_status,
    sc.impressions,
    sc.clicks,
    sc.conversions,
    sc.ctr_percent,
    round(sc.conversions * 100.0 / nullif(sc.clicks, 0), 2) as conversion_rate_percent,
    sc.campaign_cost_inr,
    sc.ad_revenue_inr,
    sc.sponsorship_revenue_inr,
    (sc.ad_revenue_inr + sc.sponsorship_revenue_inr) as total_revenue_inr,
    (sc.ad_revenue_inr + sc.sponsorship_revenue_inr) - sc.campaign_cost_inr as net_profit_inr,
    round(
        ((sc.ad_revenue_inr + sc.sponsorship_revenue_inr) - sc.campaign_cost_inr) * 100.0 / nullif(sc.campaign_cost_inr, 0),
    2) as roi_percent,
    round(sc.campaign_cost_inr / nullif(sc.clicks, 0), 2) as cost_per_click_inr,
    round(sc.campaign_cost_inr / nullif(sc.conversions, 0), 2) as cost_per_conversion_inr,
    round(sc.campaign_cost_inr / nullif(sc.impressions, 0) * 1000, 2) as cpm_inr,
    case
        when ((sc.ad_revenue_inr + sc.sponsorship_revenue_inr) - sc.campaign_cost_inr) > 0 then 'Profitable'
        when ((sc.ad_revenue_inr + sc.sponsorship_revenue_inr) - sc.campaign_cost_inr) = 0 then 'Break Even'
        else 'Loss'
    end as profitability_status
from sponsorship_campaigns sc
inner join tournaments tr on sc.tournament_id = tr.tournament_id;


-- =============================================================
-- Verify all 12 views created
-- ============================================================= 

select table_name as view_name
from information_schema.views
where table_schema = 'proleague'
order by table_name;
