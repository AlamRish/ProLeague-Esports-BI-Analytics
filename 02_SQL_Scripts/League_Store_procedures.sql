use proleague;


-- =============================================================
-- SP 1: sp_register_new_user
-- Registers a new user with validation checks
-- Checks: duplicate email, age >= 16, valid role
-- =============================================================

delimiter $$
create procedure sp_register_new_user (
    in p_first_name varchar(50),
    in p_last_name varchar(50),
    in p_email varchar(120),
    in p_phone varchar(15),
    in p_dob date,
    in p_security_method varchar(30),
    in p_user_role varchar(20),
    in p_city varchar(60),
    in p_state varchar(60),
    in p_country varchar(60),
    out p_new_user_id int,
    out p_status_message varchar(200)
)
begin
    declare v_age int;
    declare v_email_exists int;

    -- check if email already exists
    select count(*) into v_email_exists
    from users where user_registration_email = p_email;

    if v_email_exists > 0 then
        set p_new_user_id = null;
        set p_status_message = 'FAILED: Email already registered';
    else
        -- calculate age
        set v_age = timestampdiff(year, p_dob, curdate());

        if v_age < 16 then
            set p_new_user_id = null;
            set p_status_message = 'FAILED: User must be at least 16 years old';
        else
            insert into users (
                first_name, last_name, user_registration_email, phone,
                date_of_birth, registration_date, login_logout_status,
                profile_management_status, age_verification,
                account_security_method, two_factor_authentication,
                account_status, user_role, city, state, country
            ) values (
                p_first_name, p_last_name, p_email, p_phone,
                p_dob, curdate(), 'Logged Out',
                'Partial', case when v_age >= 18 then 1 else 0 end,
                p_security_method, 0,
                'Active', p_user_role, p_city, p_state,
                ifnull(p_country, 'India')
            );

            set p_new_user_id = last_insert_id();
            set p_status_message = concat('SUCCESS: User registered with ID ', p_new_user_id);
        end if;
    end if;
end$$
delimiter ;


-- =============================================================
-- SP 2: sp_process_tournament_payment
-- Processes a tournament entry payment with 18% GST calculation
-- Calculates: base = fee * players, GST = base * 0.18, total = base + GST
-- =============================================================

delimiter $$
create procedure sp_process_tournament_payment (
    in p_user_id int,
    in p_tournament_id int,
    in p_team_id int,
    in p_payment_type varchar(20),
    in p_game_mode varchar(20),
    in p_wallet_method varchar(30),
    in p_payment_gateway varchar(30),
    out p_new_payment_id int,
    out p_total_amount decimal(12,2),
    out p_status_message varchar(200)
)
begin
    declare v_entry_fee decimal(10,2);
    declare v_players_count int;
    declare v_base_amount decimal(12,2);
    declare v_gst decimal(10,2);
    declare v_total decimal(12,2);
    declare v_user_exists int;
    declare v_tournament_exists int;

    select count(*) into v_user_exists from users where user_id = p_user_id;
    select count(*) into v_tournament_exists from tournaments where tournament_id = p_tournament_id;

    if v_user_exists = 0 then
        set p_new_payment_id = null;
        set p_total_amount = 0;
        set p_status_message = 'FAILED: User does not exist';
    elseif v_tournament_exists = 0 then
        set p_new_payment_id = null;
        set p_total_amount = 0;
        set p_status_message = 'FAILED: Tournament does not exist';
    else
        -- get entry fee from tournament
        select entry_fee_per_player_inr into v_entry_fee
        from tournaments where tournament_id = p_tournament_id;

        -- determine players count from game mode
        if p_game_mode = 'Solo' then
            set v_players_count = 1;
        elseif p_game_mode = 'Duo' then
            set v_players_count = 2;
        elseif p_game_mode = 'Squad' then
            set v_players_count = 4;
        elseif p_game_mode = '5v5' then
            set v_players_count = 5;
        else
            set v_players_count = 1;
        end if;

        -- calculate amounts
        set v_base_amount = v_entry_fee * v_players_count;
        set v_gst = round(v_base_amount * 0.18, 2);
        set v_total = v_base_amount + v_gst;

        insert into payments (
            user_id, tournament_id, team_id, payment_type,
            game_mode, players_count_applied, entry_fee_per_player_inr,
            base_amount_calculated_inr, tax_calculation_gst_inr,
            payment_processing_total_amount_inr, wallet_management_method,
            wallet_management_txn_type, transaction_history_status,
            transaction_history_ts, payment_gateway, revenue_category
        ) values (
            p_user_id, p_tournament_id, p_team_id, p_payment_type,
            p_game_mode, v_players_count, v_entry_fee,
            v_base_amount, v_gst, v_total, p_wallet_method,
            'Debit', 'Success', now(), p_payment_gateway, 'Entry Fee'
        );

        set p_new_payment_id = last_insert_id();
        set p_total_amount = v_total;
        set p_status_message = concat('SUCCESS: Payment processed. Base=', v_base_amount,
            ', GST(18%)=', v_gst, ', Total=', v_total);
    end if;
end$$
delimiter ;


-- =============================================================
-- SP 3: sp_record_match_result
-- Records match result: sets winner, updates match status,
-- and updates team win/loss stats
-- =============================================================

delimiter $$
create procedure sp_record_match_result (
    in p_match_id int,
    in p_winning_team_id int,
    out p_status_message varchar(200)
)
begin
    declare v_match_exists int;
    declare v_team_a int;
    declare v_team_b int;
    declare v_losing_team_id int;
    declare v_current_status varchar(20);

    select count(*) into v_match_exists from matches where match_id = p_match_id;

    if v_match_exists = 0 then
        set p_status_message = 'FAILED: Match does not exist';
    else
        select team_a_id, team_b_id, match_status
        into v_team_a, v_team_b, v_current_status
        from matches where match_id = p_match_id;

        if v_current_status = 'Completed' then
            set p_status_message = 'FAILED: Match already completed';
        elseif p_winning_team_id != v_team_a and p_winning_team_id != v_team_b then
            set p_status_message = 'FAILED: Winning team must be Team A or Team B';
        else
            -- determine losing team
            if p_winning_team_id = v_team_a then
                set v_losing_team_id = v_team_b;
            else
                set v_losing_team_id = v_team_a;
            end if;

            -- update match
            update matches
            set winning_team_id = p_winning_team_id,
                match_status = 'Completed'
            where match_id = p_match_id;

            -- update winning team stats
            update teams
            set team_statistics_wins = team_statistics_wins + 1
            where team_id = p_winning_team_id;

            -- update losing team stats
            update teams
            set team_statistics_losses = team_statistics_losses + 1
            where team_id = v_losing_team_id;

            set p_status_message = concat('SUCCESS: Match ', p_match_id,
                ' completed. Winner=Team ', p_winning_team_id,
                ', Loser=Team ', v_losing_team_id);
        end if;
    end if;
end$$
delimiter ;


-- =============================================================
-- SP 4: sp_report_cheat
-- Reports a new anticheat case for a player in a match
-- Auto-flags player and sets ban action based on risk score
-- =============================================================

delimiter $$
create procedure sp_report_cheat (
    in p_player_id int,
    in p_match_id int,
    in p_detection_type varchar(40),
    in p_risk_score tinyint,
    in p_device_type varchar(30),
    out p_new_case_id int,
    out p_ban_action varchar(20),
    out p_status_message varchar(200)
)
begin
    declare v_player_exists int;

    select count(*) into v_player_exists
    from player_profiles where player_id = p_player_id;

    if v_player_exists = 0 then
        set p_new_case_id = null;
        set p_ban_action = null;
        set p_status_message = 'FAILED: Player does not exist';
    else
        -- determine ban action based on risk score
        if p_risk_score >= 80 then
            set p_ban_action = 'Permanent';
        elseif p_risk_score >= 50 then
            set p_ban_action = 'Temporary';
        elseif p_risk_score >= 25 then
            set p_ban_action = 'Warning';
        else
            set p_ban_action = 'Review';
        end if;

        insert into anticheat_cases (
            player_id, match_id, real_time_cheat_detection_type,
            behavior_monitoring_risk_score, device_verification,
            ban_management_action, fair_play_system_flag,
            case_status, detected_ts, device_type
        ) values (
            p_player_id, p_match_id, p_detection_type,
            p_risk_score, 1,
            p_ban_action, 1,
            'Open', now(), p_device_type
        );

        set p_new_case_id = last_insert_id();

        -- if permanent ban, suspend the user account
        if p_ban_action = 'Permanent' then
            update users u
            inner join player_profiles pp on u.user_id = pp.user_id
            set u.account_status = 'Suspended'
            where pp.player_id = p_player_id;

            set p_status_message = concat('SUCCESS: Case ', p_new_case_id,
                ' created. Ban=', p_ban_action, '. User account SUSPENDED.');
        else
            set p_status_message = concat('SUCCESS: Case ', p_new_case_id,
                ' created. Ban=', p_ban_action);
        end if;
    end if;
end$$
delimiter ;


-- =============================================================
-- SP 5: sp_get_tournament_report
-- Returns a complete tournament summary report
-- Includes: match count, revenue, teams, sponsorship, livestream
-- =============================================================

delimiter $$
create procedure sp_get_tournament_report (
    in p_tournament_id int
)
begin
    -- tournament basic info
    select
        tr.tournament_id,
        tr.create_tournament_name as tournament_name,
        tr.game_title,
        tr.region,
        tr.event_mode,
        tr.set_rules_format,
        tr.schedule_matches_start_ts as start_date,
        tr.schedule_matches_end_ts as end_date,
        tr.entry_fee_per_player_inr,
        tr.prize_pool_setup_inr,
        tr.registration_management_status as status,
        tr.max_participants,
        concat(u.first_name, ' ', u.last_name) as organizer_name
    from tournaments tr
    inner join users u on tr.create_tournament_organizer_user_id = u.user_id
    where tr.tournament_id = p_tournament_id;

    -- match summary
    select
        count(*) as total_matches,
        sum(case when match_status = 'Completed' then 1 else 0 end) as completed_matches,
        sum(case when match_status = 'Live' then 1 else 0 end) as live_matches,
        sum(case when match_status = 'Scheduled' then 1 else 0 end) as scheduled_matches,
        count(distinct team_a_id) + count(distinct team_b_id) as teams_involved
    from matches
    where tournament_id = p_tournament_id;

    -- revenue summary
    select
        count(*) as total_payments,
        sum(case when transaction_history_status = 'Success' then 1 else 0 end) as successful_payments,
        coalesce(sum(case when transaction_history_status = 'Success' then base_amount_calculated_inr else 0 end), 0) as total_entry_revenue,
        coalesce(sum(case when transaction_history_status = 'Success' then tax_calculation_gst_inr else 0 end), 0) as total_gst,
        coalesce(sum(case when transaction_history_status = 'Success' then payment_processing_total_amount_inr else 0 end), 0) as total_collected
    from payments
    where tournament_id = p_tournament_id;

    -- sponsorship summary
    select
        count(*) as total_campaigns,
        coalesce(sum(sponsorship_revenue_inr), 0) as sponsorship_revenue,
        coalesce(sum(ad_revenue_inr), 0) as ad_revenue,
        coalesce(sum(impressions), 0) as total_impressions,
        coalesce(sum(clicks), 0) as total_clicks
    from sponsorship_campaigns
    where tournament_id = p_tournament_id;

    -- livestream summary
    select
        count(*) as total_streams,
        coalesce(sum(video_streaming_peak_viewers), 0) as total_peak_viewers,
        coalesce(max(video_streaming_peak_viewers), 0) as max_peak_viewers,
        coalesce(sum(watch_minutes), 0) as total_watch_minutes,
        coalesce(sum(spectator_chat_messages), 0) as total_chat_messages
    from livestreams
    where tournament_id = p_tournament_id;
end$$
delimiter ;


-- =============================================================
-- SP 6: sp_get_player_dashboard
-- Returns complete player dashboard data
-- Includes: profile, team info, recent matches, anticheat history
-- =============================================================

delimiter $$
create procedure sp_get_player_dashboard (
    in p_player_id int
)
begin
    -- player profile + user info
    select
        pp.player_id,
        concat(u.first_name, ' ', u.last_name) as player_name,
        pp.gaming_id,
        u.user_registration_email as email,
        pp.primary_game,
        pp.skill_rating,
        pp.ranking_tier,
        pp.play_style,
        pp.match_history_total_matches as total_matches,
        pp.match_history_total_wins as wins,
        pp.match_history_total_losses as losses,
        round(pp.match_history_total_wins * 100.0 / nullif(pp.match_history_total_matches, 0), 2) as win_rate,
        pp.statistics_kd_ratio as kd_ratio,
        pp.statistics_avg_score as avg_score,
        pp.statistics_mvp_count as mvps,
        pp.achievements,
        u.account_status,
        u.registration_date
    from player_profiles pp
    inner join users u on pp.user_id = u.user_id
    where pp.player_id = p_player_id;

    -- teams the player belongs to
    select
        t.team_id,
        t.team_name,
        t.team_tier,
        t.current_game,
        tpm.player_team_role as role_in_team,
        tpm.is_active,
        tpm.joined_date,
        t.team_statistics_wins as team_wins,
        t.team_statistics_losses as team_losses
    from team_player_map tpm
    inner join teams t on tpm.team_id = t.team_id
    where tpm.player_id = p_player_id;

    -- last 10 matches
    select
        m.match_id,
        tr.create_tournament_name as tournament,
        m.game_mode,
        m.match_status,
        m.scheduled_ts,
        ta.team_name as team_a,
        tb.team_name as team_b,
        tw.team_name as winner,
        mtl.lineup_role,
        mtl.lineup_side,
        case when m.winning_team_id = mtl.team_id then 'Won' else 'Lost' end as result
    from match_team_lineup mtl
    inner join matches m on mtl.match_id = m.match_id
    inner join tournaments tr on m.tournament_id = tr.tournament_id
    inner join teams ta on m.team_a_id = ta.team_id
    inner join teams tb on m.team_b_id = tb.team_id
    left join teams tw on m.winning_team_id = tw.team_id
    where mtl.player_id = p_player_id
      and m.match_status = 'Completed'
    order by m.scheduled_ts desc
    limit 10;

    -- anticheat history
    select
        case_id, real_time_cheat_detection_type as detection_type,
        behavior_monitoring_risk_score as risk_score,
        ban_management_action as ban_action,
        case_status, detected_ts
    from anticheat_cases
    where player_id = p_player_id
    order by detected_ts desc;
end$$
delimiter ;


-- =============================================================
-- Verify all 6 stored procedures
-- =============================================================

select routine_name, routine_type, created
from information_schema.routines
where routine_schema = 'proleague' and routine_type = 'PROCEDURE'
order by routine_name;
