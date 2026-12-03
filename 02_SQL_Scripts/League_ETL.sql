use proleague;

set foreign_key_checks = 0;


insert into game_mode_rules (game_mode, min_players_per_team, max_players_per_team, payment_level, description)
select
    NULLIF(TRIM(s.game_mode),'') as game_mode,
    CAST(CAST(NULLIF(TRIM(s.min_players_per_team),'') AS DECIMAL(20,4)) AS SIGNED) as min_players_per_team,
    CAST(CAST(NULLIF(TRIM(s.max_players_per_team),'') AS DECIMAL(20,4)) AS SIGNED) as max_players_per_team,
    NULLIF(TRIM(s.payment_level),'') as payment_level,
    NULLIF(TRIM(s.description),'') as description
from stg_game_mode_rules s;

-- ---- stg_user_management  ->  users ----
insert into users (user_id, first_name, last_name, user_registration_email, phone, date_of_birth, registration_date, last_login_ts, login_logout_status, profile_management_status, age_verification, account_security_method, two_factor_authentication, account_status, user_role, city, state, country)
select
    CAST(CAST(NULLIF(TRIM(s.user_id),'') AS DECIMAL(20,4)) AS SIGNED) as user_id,
    NULLIF(TRIM(s.first_name),'') as first_name,
    NULLIF(TRIM(s.last_name),'') as last_name,
    NULLIF(TRIM(s.user_registration_email),'') as user_registration_email,
    NULLIF(TRIM(s.phone),'') as phone,
    STR_TO_DATE(NULLIF(TRIM(s.date_of_birth),''), '%Y-%m-%d') as date_of_birth,
    STR_TO_DATE(NULLIF(TRIM(s.registration_date),''), '%Y-%m-%d') as registration_date,
    STR_TO_DATE(NULLIF(TRIM(s.last_login_ts),''), '%Y-%m-%d %H:%i:%s') as last_login_ts,
    NULLIF(TRIM(s.login_logout_status),'') as login_logout_status,
    NULLIF(TRIM(s.profile_management_status),'') as profile_management_status,
    CAST(CAST(NULLIF(TRIM(s.age_verification),'') AS DECIMAL(20,4)) AS SIGNED) as age_verification,
    NULLIF(TRIM(s.account_security_method),'') as account_security_method,
    CAST(CAST(NULLIF(TRIM(s.two_factor_authentication),'') AS DECIMAL(20,4)) AS SIGNED) as two_factor_authentication,
    NULLIF(TRIM(s.account_status),'') as account_status,
    NULLIF(TRIM(s.user_role),'') as user_role,
    NULLIF(TRIM(s.city),'') as city,
    NULLIF(TRIM(s.state),'') as state,
    NULLIF(TRIM(s.country),'') as country
from stg_user_management s;

-- ---- stg_player_profiles  ->  player_profiles ----
insert into player_profiles (player_id, user_id, gaming_id, primary_game, skill_rating, ranking_tier, achievements, match_history_total_matches, match_history_total_wins, match_history_total_losses, statistics_kd_ratio, statistics_avg_score, statistics_mvp_count, play_style)
select
    CAST(CAST(NULLIF(TRIM(s.player_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_id,
    CAST(CAST(NULLIF(TRIM(s.user_id),'') AS DECIMAL(20,4)) AS SIGNED) as user_id,
    NULLIF(TRIM(s.gaming_id),'') as gaming_id,
    NULLIF(TRIM(s.primary_game),'') as primary_game,
    CAST(CAST(NULLIF(TRIM(s.skill_rating),'') AS DECIMAL(20,4)) AS SIGNED) as skill_rating,
    NULLIF(TRIM(s.ranking_tier),'') as ranking_tier,
    CAST(CAST(NULLIF(TRIM(s.achievements),'') AS DECIMAL(20,4)) AS SIGNED) as achievements,
    CAST(CAST(NULLIF(TRIM(s.match_history_total_matches),'') AS DECIMAL(20,4)) AS SIGNED) as match_history_total_matches,
    CAST(CAST(NULLIF(TRIM(s.match_history_total_wins),'') AS DECIMAL(20,4)) AS SIGNED) as match_history_total_wins,
    CAST(CAST(NULLIF(TRIM(s.match_history_total_losses),'') AS DECIMAL(20,4)) AS SIGNED) as match_history_total_losses,
    CAST(NULLIF(TRIM(s.statistics_kd_ratio),'') AS DECIMAL(6,2)) as statistics_kd_ratio,
    CAST(NULLIF(TRIM(s.statistics_avg_score),'') AS DECIMAL(8,2)) as statistics_avg_score,
    CAST(CAST(NULLIF(TRIM(s.statistics_mvp_count),'') AS DECIMAL(20,4)) AS SIGNED) as statistics_mvp_count,
    NULLIF(TRIM(s.play_style),'') as play_style
from stg_player_profiles s;

-- ---- stg_team_management  ->  teams ----
insert into teams (team_id, team_name, city, state, team_tier, current_game, captain_player_id, team_statistics_wins, team_statistics_losses, status, created_date)
select
    CAST(CAST(NULLIF(TRIM(s.team_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_id,
    NULLIF(TRIM(s.team_name),'') as team_name,
    NULLIF(TRIM(s.city),'') as city,
    NULLIF(TRIM(s.state),'') as state,
    NULLIF(TRIM(s.team_tier),'') as team_tier,
    NULLIF(TRIM(s.current_game),'') as current_game,
    CAST(CAST(NULLIF(TRIM(s.captain_player_id),'') AS DECIMAL(20,4)) AS SIGNED) as captain_player_id,
    CAST(CAST(NULLIF(TRIM(s.team_statistics_wins),'') AS DECIMAL(20,4)) AS SIGNED) as team_statistics_wins,
    CAST(CAST(NULLIF(TRIM(s.team_statistics_losses),'') AS DECIMAL(20,4)) AS SIGNED) as team_statistics_losses,
    NULLIF(TRIM(s.status),'') as status,
    STR_TO_DATE(NULLIF(TRIM(s.created_date),''), '%Y-%m-%d') as created_date
from stg_team_management s;

-- ---- stg_team_player_map  ->  team_player_map ----
insert into team_player_map (team_player_map_id, team_id, player_id, player_team_role, is_active, lineup_order, joined_date)
select
    CAST(CAST(NULLIF(TRIM(s.team_player_map_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_player_map_id,
    CAST(CAST(NULLIF(TRIM(s.team_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_id,
    CAST(CAST(NULLIF(TRIM(s.player_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_id,
    NULLIF(TRIM(s.player_team_role),'') as player_team_role,
    CAST(CAST(NULLIF(TRIM(s.is_active),'') AS DECIMAL(20,4)) AS SIGNED) as is_active,
    CAST(CAST(NULLIF(TRIM(s.lineup_order),'') AS DECIMAL(20,4)) AS SIGNED) as lineup_order,
    STR_TO_DATE(NULLIF(TRIM(s.joined_date),''), '%Y-%m-%d') as joined_date
from stg_team_player_map s;

-- ---- stg_tournament_management  ->  tournaments ----
insert into tournaments (tournament_id, create_tournament_name, create_tournament_organizer_user_id, game_title, region, set_rules_format, schedule_matches_start_ts, schedule_matches_end_ts, bracket_generation_type, entry_fee_per_player_inr, prize_pool_setup_inr, registration_management_status, participant_type, event_mode, max_participants)
select
    CAST(CAST(NULLIF(TRIM(s.tournament_id),'') AS DECIMAL(20,4)) AS SIGNED) as tournament_id,
    NULLIF(TRIM(s.create_tournament_name),'') as create_tournament_name,
    CAST(CAST(NULLIF(TRIM(s.create_tournament_organizer_user_id),'') AS DECIMAL(20,4)) AS SIGNED) as create_tournament_organizer_user_id,
    NULLIF(TRIM(s.game_title),'') as game_title,
    NULLIF(TRIM(s.region),'') as region,
    NULLIF(TRIM(s.set_rules_format),'') as set_rules_format,
    STR_TO_DATE(NULLIF(TRIM(s.schedule_matches_start_ts),''), '%Y-%m-%d %H:%i:%s') as schedule_matches_start_ts,
    STR_TO_DATE(NULLIF(TRIM(s.schedule_matches_end_ts),''), '%Y-%m-%d %H:%i:%s') as schedule_matches_end_ts,
    NULLIF(TRIM(s.bracket_generation_type),'') as bracket_generation_type,
    CAST(NULLIF(TRIM(s.entry_fee_per_player_inr),'') AS DECIMAL(10,2)) as entry_fee_per_player_inr,
    CAST(NULLIF(TRIM(s.prize_pool_setup_inr),'') AS DECIMAL(12,2)) as prize_pool_setup_inr,
    NULLIF(TRIM(s.registration_management_status),'') as registration_management_status,
    NULLIF(TRIM(s.participant_type),'') as participant_type,
    NULLIF(TRIM(s.event_mode),'') as event_mode,
    CAST(CAST(NULLIF(TRIM(s.max_participants),'') AS DECIMAL(20,4)) AS SIGNED) as max_participants
from stg_tournament_management s;

-- ---- stg_matchmaking_system  ->  matches ----
insert into matches (match_id, tournament_id, game_mode, match_status, scheduled_ts, team_a_id, team_b_id, winning_team_id, latency_optimization_ms, queue_management_status, queue_management_wait_seconds, network_provider, server_region, match_type)
select
    CAST(CAST(NULLIF(TRIM(s.match_id),'') AS DECIMAL(20,4)) AS SIGNED) as match_id,
    CAST(CAST(NULLIF(TRIM(s.tournament_id),'') AS DECIMAL(20,4)) AS SIGNED) as tournament_id,
    NULLIF(TRIM(s.game_mode),'') as game_mode,
    NULLIF(TRIM(s.match_status),'') as match_status,
    STR_TO_DATE(NULLIF(TRIM(s.scheduled_ts),''), '%Y-%m-%d %H:%i:%s') as scheduled_ts,
    CAST(CAST(NULLIF(TRIM(s.team_a_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_a_id,
    CAST(CAST(NULLIF(TRIM(s.team_b_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_b_id,
    CAST(CAST(NULLIF(TRIM(s.winning_team_id),'') AS DECIMAL(20,4)) AS SIGNED) as winning_team_id,
    CAST(CAST(NULLIF(TRIM(s.latency_optimization_ms),'') AS DECIMAL(20,4)) AS SIGNED) as latency_optimization_ms,
    NULLIF(TRIM(s.queue_management_status),'') as queue_management_status,
    CAST(CAST(NULLIF(TRIM(s.queue_management_wait_seconds),'') AS DECIMAL(20,4)) AS SIGNED) as queue_management_wait_seconds,
    NULLIF(TRIM(s.network_provider),'') as network_provider,
    NULLIF(TRIM(s.server_region),'') as server_region,
    NULLIF(TRIM(s.match_type),'') as match_type
from stg_matchmaking_system s;

-- ---- stg_match_team_lineup  ->  match_team_lineup ----
insert into match_team_lineup (lineup_id, match_id, team_id, player_id, player_slot_no, lineup_role, is_starting_player, game_mode, lineup_side)
select
    CAST(CAST(NULLIF(TRIM(s.lineup_id),'') AS DECIMAL(20,4)) AS SIGNED) as lineup_id,
    CAST(CAST(NULLIF(TRIM(s.match_id),'') AS DECIMAL(20,4)) AS SIGNED) as match_id,
    CAST(CAST(NULLIF(TRIM(s.team_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_id,
    CAST(CAST(NULLIF(TRIM(s.player_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_id,
    CAST(CAST(NULLIF(TRIM(s.player_slot_no),'') AS DECIMAL(20,4)) AS SIGNED) as player_slot_no,
    NULLIF(TRIM(s.lineup_role),'') as lineup_role,
    CAST(CAST(NULLIF(TRIM(s.is_starting_player),'') AS DECIMAL(20,4)) AS SIGNED) as is_starting_player,
    NULLIF(TRIM(s.game_mode),'') as game_mode,
    NULLIF(TRIM(s.lineup_side),'') as lineup_side
from stg_match_team_lineup s;

-- ---- stg_leaderboard_system  ->  leaderboard ----
insert into leaderboard (leaderboard_id, player_id, team_id, season_name, game_title, global_rankings, regional_rankings, season_rankings, player_statistics_kd_ratio, player_statistics_total_points, team_rankings, region)
select
    CAST(CAST(NULLIF(TRIM(s.leaderboard_id),'') AS DECIMAL(20,4)) AS SIGNED) as leaderboard_id,
    CAST(CAST(NULLIF(TRIM(s.player_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_id,
    CAST(CAST(NULLIF(TRIM(s.team_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_id,
    NULLIF(TRIM(s.season_name),'') as season_name,
    NULLIF(TRIM(s.game_title),'') as game_title,
    CAST(CAST(NULLIF(TRIM(s.global_rankings),'') AS DECIMAL(20,4)) AS SIGNED) as global_rankings,
    CAST(CAST(NULLIF(TRIM(s.regional_rankings),'') AS DECIMAL(20,4)) AS SIGNED) as regional_rankings,
    CAST(CAST(NULLIF(TRIM(s.season_rankings),'') AS DECIMAL(20,4)) AS SIGNED) as season_rankings,
    CAST(NULLIF(TRIM(s.player_statistics_kd_ratio),'') AS DECIMAL(6,2)) as player_statistics_kd_ratio,
    CAST(CAST(NULLIF(TRIM(s.player_statistics_total_points),'') AS DECIMAL(20,4)) AS SIGNED) as player_statistics_total_points,
    CAST(CAST(NULLIF(TRIM(s.team_rankings),'') AS DECIMAL(20,4)) AS SIGNED) as team_rankings,
    NULLIF(TRIM(s.region),'') as region
from stg_leaderboard_system s;

-- ---- stg_livestream  ->  livestreams ----
insert into livestreams (stream_id, match_id, tournament_id, stream_platform, stream_status, stream_start_ts, video_streaming_peak_viewers, spectator_chat_messages, match_recording_available, watch_minutes, stream_session_id)
select
    CAST(CAST(NULLIF(TRIM(s.stream_id),'') AS DECIMAL(20,4)) AS SIGNED) as stream_id,
    CAST(CAST(NULLIF(TRIM(s.match_id),'') AS DECIMAL(20,4)) AS SIGNED) as match_id,
    CAST(CAST(NULLIF(TRIM(s.tournament_id),'') AS DECIMAL(20,4)) AS SIGNED) as tournament_id,
    NULLIF(TRIM(s.stream_platform),'') as stream_platform,
    NULLIF(TRIM(s.stream_status),'') as stream_status,
    STR_TO_DATE(NULLIF(TRIM(s.stream_start_ts),''), '%Y-%m-%d %H:%i:%s') as stream_start_ts,
    CAST(CAST(NULLIF(TRIM(s.video_streaming_peak_viewers),'') AS DECIMAL(20,4)) AS SIGNED) as video_streaming_peak_viewers,
    CAST(CAST(NULLIF(TRIM(s.spectator_chat_messages),'') AS DECIMAL(20,4)) AS SIGNED) as spectator_chat_messages,
    CAST(CAST(NULLIF(TRIM(s.match_recording_available),'') AS DECIMAL(20,4)) AS SIGNED) as match_recording_available,
    CAST(CAST(NULLIF(TRIM(s.watch_minutes),'') AS DECIMAL(20,4)) AS SIGNED) as watch_minutes,
    CAST(CAST(NULLIF(TRIM(s.stream_session_id),'') AS DECIMAL(20,4)) AS SIGNED) as stream_session_id
from stg_livestream s;

-- ---- stg_prize_payments_system  ->  payments ----
insert into payments (payment_id, user_id, tournament_id, team_id, payment_type, game_mode, players_count_applied, entry_fee_per_player_inr, base_amount_calculated_inr, tax_calculation_gst_inr, payment_processing_total_amount_inr, wallet_management_method, wallet_management_txn_type, transaction_history_status, transaction_history_ts, payment_gateway, revenue_category)
select
    CAST(CAST(NULLIF(TRIM(s.payment_id),'') AS DECIMAL(20,4)) AS SIGNED) as payment_id,
    CAST(CAST(NULLIF(TRIM(s.user_id),'') AS DECIMAL(20,4)) AS SIGNED) as user_id,
    CAST(CAST(NULLIF(TRIM(s.tournament_id),'') AS DECIMAL(20,4)) AS SIGNED) as tournament_id,
    CAST(CAST(NULLIF(TRIM(s.team_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_id,
    NULLIF(TRIM(s.payment_type),'') as payment_type,
    NULLIF(TRIM(s.game_mode),'') as game_mode,
    CAST(CAST(NULLIF(TRIM(s.players_count_applied),'') AS DECIMAL(20,4)) AS SIGNED) as players_count_applied,
    CAST(NULLIF(TRIM(s.entry_fee_per_player_inr),'') AS DECIMAL(10,2)) as entry_fee_per_player_inr,
    CAST(NULLIF(TRIM(s.base_amount_calculated_inr),'') AS DECIMAL(12,2)) as base_amount_calculated_inr,
    CAST(NULLIF(TRIM(s.tax_calculation_gst_inr),'') AS DECIMAL(10,2)) as tax_calculation_gst_inr,
    CAST(NULLIF(TRIM(s.payment_processing_total_amount_inr),'') AS DECIMAL(12,2)) as payment_processing_total_amount_inr,
    NULLIF(TRIM(s.wallet_management_method),'') as wallet_management_method,
    NULLIF(TRIM(s.wallet_management_txn_type),'') as wallet_management_txn_type,
    NULLIF(TRIM(s.transaction_history_status),'') as transaction_history_status,
    STR_TO_DATE(NULLIF(TRIM(s.transaction_history_ts),''), '%Y-%m-%d %H:%i:%s') as transaction_history_ts,
    NULLIF(TRIM(s.payment_gateway),'') as payment_gateway,
    NULLIF(TRIM(s.revenue_category),'') as revenue_category
from stg_prize_payments_system s;

-- ---- stg_anticheat_system  ->  anticheat_cases ----
insert into anticheat_cases (case_id, player_id, match_id, real_time_cheat_detection_type, behavior_monitoring_risk_score, device_verification, ban_management_action, fair_play_system_flag, case_status, detected_ts, device_type)
select
    CAST(CAST(NULLIF(TRIM(s.case_id),'') AS DECIMAL(20,4)) AS SIGNED) as case_id,
    CAST(CAST(NULLIF(TRIM(s.player_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_id,
    CAST(CAST(NULLIF(TRIM(s.match_id),'') AS DECIMAL(20,4)) AS SIGNED) as match_id,
    NULLIF(TRIM(s.real_time_cheat_detection_type),'') as real_time_cheat_detection_type,
    CAST(CAST(NULLIF(TRIM(s.behavior_monitoring_risk_score),'') AS DECIMAL(20,4)) AS SIGNED) as behavior_monitoring_risk_score,
    CAST(CAST(NULLIF(TRIM(s.device_verification),'') AS DECIMAL(20,4)) AS SIGNED) as device_verification,
    NULLIF(TRIM(s.ban_management_action),'') as ban_management_action,
    CAST(CAST(NULLIF(TRIM(s.fair_play_system_flag),'') AS DECIMAL(20,4)) AS SIGNED) as fair_play_system_flag,
    NULLIF(TRIM(s.case_status),'') as case_status,
    STR_TO_DATE(NULLIF(TRIM(s.detected_ts),''), '%Y-%m-%d %H:%i:%s') as detected_ts,
    NULLIF(TRIM(s.device_type),'') as device_type
from stg_anticheat_system s;

 

-- ---- stg_notification_system  ->  notifications ----
insert into notifications (notification_id, user_id, notification_type, related_tournament_id, related_match_id, match_reminders, tournament_updates, results_notification, system_alerts, channel, sent_ts, delivery_status, priority)
select
    CAST(CAST(NULLIF(TRIM(s.notification_id),'') AS DECIMAL(20,4)) AS SIGNED) as notification_id,
    CAST(CAST(NULLIF(TRIM(s.user_id),'') AS DECIMAL(20,4)) AS SIGNED) as user_id,
    NULLIF(TRIM(s.notification_type),'') as notification_type,
    CAST(CAST(NULLIF(TRIM(s.related_tournament_id),'') AS DECIMAL(20,4)) AS SIGNED) as related_tournament_id,
    CAST(CAST(NULLIF(TRIM(s.related_match_id),'') AS DECIMAL(20,4)) AS SIGNED) as related_match_id,
    NULLIF(TRIM(s.match_reminders),'') as match_reminders,
    NULLIF(TRIM(s.tournament_updates),'') as tournament_updates,
    NULLIF(TRIM(s.results_notification),'') as results_notification,
    NULLIF(TRIM(s.system_alerts),'') as system_alerts,
    NULLIF(TRIM(s.channel),'') as channel,
    STR_TO_DATE(NULLIF(TRIM(s.sent_ts),''), '%Y-%m-%d %H:%i:%s') as sent_ts,
    NULLIF(TRIM(s.delivery_status),'') as delivery_status,
    NULLIF(TRIM(s.priority),'') as priority
from stg_notification_system s;

-- ---- stg_sponsorship_advertising  ->  sponsorship_campaigns ----
insert into sponsorship_campaigns (campaign_id, tournament_id, brand_partnerships_sponsor_name, ad_campaigns_type, sponsor_banners_placement, brand_partnerships_tier, promotion_management_offer_type, impressions, clicks, conversions, campaign_cost_inr, campaign_status, ctr_percent, ad_revenue_inr, sponsorship_revenue_inr)
select
    CAST(CAST(NULLIF(TRIM(s.campaign_id),'') AS DECIMAL(20,4)) AS SIGNED) as campaign_id,
    CAST(CAST(NULLIF(TRIM(s.tournament_id),'') AS DECIMAL(20,4)) AS SIGNED) as tournament_id,
    NULLIF(TRIM(s.brand_partnerships_sponsor_name),'') as brand_partnerships_sponsor_name,
    NULLIF(TRIM(s.ad_campaigns_type),'') as ad_campaigns_type,
    NULLIF(TRIM(s.sponsor_banners_placement),'') as sponsor_banners_placement,
    NULLIF(TRIM(s.brand_partnerships_tier),'') as brand_partnerships_tier,
    NULLIF(TRIM(s.promotion_management_offer_type),'') as promotion_management_offer_type,
    CAST(CAST(NULLIF(TRIM(s.impressions),'') AS DECIMAL(20,4)) AS SIGNED) as impressions,
    CAST(CAST(NULLIF(TRIM(s.clicks),'') AS DECIMAL(20,4)) AS SIGNED) as clicks,
    CAST(CAST(NULLIF(TRIM(s.conversions),'') AS DECIMAL(20,4)) AS SIGNED) as conversions,
    CAST(NULLIF(TRIM(s.campaign_cost_inr),'') AS DECIMAL(12,2)) as campaign_cost_inr,
    NULLIF(TRIM(s.campaign_status),'') as campaign_status,
    CAST(NULLIF(TRIM(s.ctr_percent),'') AS DECIMAL(5,2)) as ctr_percent,
    CAST(NULLIF(TRIM(s.ad_revenue_inr),'') AS DECIMAL(12,2)) as ad_revenue_inr,
    CAST(NULLIF(TRIM(s.sponsorship_revenue_inr),'') AS DECIMAL(12,2)) as sponsorship_revenue_inr
from stg_sponsorship_advertising s;


-- ---- stg_admin_dashboard  ->  admin_dashboard_daily ----
insert into admin_dashboard_daily (admin_dashboard_id, report_date, user_management_total_users, tournament_control_total_tournaments, payment_entry_fee_revenue_inr, platform_commission_inr, sponsorship_revenue_inr, ad_revenue_inr, revenue_tracking_total_inr, fraud_detection_cases, platform_analytics_daily_active_users, platform_analytics_live_viewers, fraud_detection_risk_level, page_views, disputes_count)
select
    CAST(CAST(NULLIF(TRIM(s.admin_dashboard_id),'') AS DECIMAL(20,4)) AS SIGNED) as admin_dashboard_id,
    STR_TO_DATE(NULLIF(TRIM(s.report_date),''), '%d-%m-%Y') as report_date,
    CAST(CAST(NULLIF(TRIM(s.user_management_total_users),'') AS DECIMAL(20,4)) AS SIGNED) as user_management_total_users,
    CAST(CAST(NULLIF(TRIM(s.tournament_control_total_tournaments),'') AS DECIMAL(20,4)) AS SIGNED) as tournament_control_total_tournaments,
    CAST(NULLIF(TRIM(s.payment_entry_fee_revenue_inr),'') AS DECIMAL(14,2)) as payment_entry_fee_revenue_inr,
    CAST(NULLIF(TRIM(s.platform_commission_inr),'') AS DECIMAL(14,2)) as platform_commission_inr,
    CAST(NULLIF(TRIM(s.sponsorship_revenue_inr),'') AS DECIMAL(14,2)) as sponsorship_revenue_inr,
    CAST(NULLIF(TRIM(s.ad_revenue_inr),'') AS DECIMAL(14,2)) as ad_revenue_inr,
    CAST(NULLIF(TRIM(s.revenue_tracking_total_inr),'') AS DECIMAL(14,2)) as revenue_tracking_total_inr,
    CAST(CAST(NULLIF(TRIM(s.fraud_detection_cases),'') AS DECIMAL(20,4)) AS SIGNED) as fraud_detection_cases,
    CAST(CAST(NULLIF(TRIM(s.platform_analytics_daily_active_users),'') AS DECIMAL(20,4)) AS SIGNED) as platform_analytics_daily_active_users,
    CAST(CAST(NULLIF(TRIM(s.platform_analytics_live_viewers),'') AS DECIMAL(20,4)) AS SIGNED) as platform_analytics_live_viewers,
    NULLIF(TRIM(s.fraud_detection_risk_level),'') as fraud_detection_risk_level,
    CAST(CAST(NULLIF(TRIM(s.page_views),'') AS DECIMAL(20,4)) AS SIGNED) as page_views,
    CAST(CAST(NULLIF(TRIM(s.disputes_count),'') AS DECIMAL(20,4)) AS SIGNED) as disputes_count
from stg_admin_dashboard s;

-- ---- stg_team_player_summary  ->  team_player_summary ----
insert into team_player_summary (team_id, team_name, players_count, captain_player_id, player_1_id, player_2_id, player_3_id, player_4_id, player_5_id, current_game, state)
select
    CAST(CAST(NULLIF(TRIM(s.team_id),'') AS DECIMAL(20,4)) AS SIGNED) as team_id,
    NULLIF(TRIM(s.team_name),'') as team_name,
    CAST(CAST(NULLIF(TRIM(s.players_count),'') AS DECIMAL(20,4)) AS SIGNED) as players_count,
    CAST(CAST(NULLIF(TRIM(s.captain_player_id),'') AS DECIMAL(20,4)) AS SIGNED) as captain_player_id,
    CAST(CAST(NULLIF(TRIM(s.player_1_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_1_id,
    CAST(CAST(NULLIF(TRIM(s.player_2_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_2_id,
    CAST(CAST(NULLIF(TRIM(s.player_3_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_3_id,
    CAST(CAST(NULLIF(TRIM(s.player_4_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_4_id,
    CAST(CAST(NULLIF(TRIM(s.player_5_id),'') AS DECIMAL(20,4)) AS SIGNED) as player_5_id,
    NULLIF(TRIM(s.current_game),'') as current_game,
    NULLIF(TRIM(s.state),'') as state
from stg_team_player_summary s;

set foreign_key_checks = 1;


SELECT 'game_mode_rules' AS table_name, COUNT(*) AS row_count FROM game_mode_rules
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'player_profiles', COUNT(*) FROM player_profiles
UNION ALL SELECT 'teams', COUNT(*) FROM teams
UNION ALL SELECT 'team_player_map', COUNT(*) FROM team_player_map
UNION ALL SELECT 'tournaments', COUNT(*) FROM tournaments
UNION ALL SELECT 'matches', COUNT(*) FROM matches
UNION ALL SELECT 'match_team_lineup', COUNT(*) FROM match_team_lineup
UNION ALL SELECT 'leaderboard', COUNT(*) FROM leaderboard
UNION ALL SELECT 'livestreams', COUNT(*) FROM livestreams
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'anticheat_cases', COUNT(*) FROM anticheat_cases
UNION ALL SELECT 'notifications', COUNT(*) FROM notifications
UNION ALL SELECT 'sponsorship_campaigns', COUNT(*) FROM sponsorship_campaigns
UNION ALL SELECT 'admin_dashboard_daily', COUNT(*) FROM admin_dashboard_daily
UNION ALL SELECT 'team_player_summary', COUNT(*) FROM team_player_summary;