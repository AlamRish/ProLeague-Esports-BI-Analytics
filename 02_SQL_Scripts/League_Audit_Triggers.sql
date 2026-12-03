use proleague;


-- =============================================================
-- AUDIT LOG TABLE
-- Stores all tracked changes across critical tables
-- =============================================================

create table audit_log (
audit_id bigint primary key auto_increment,
table_name varchar(100) not null,
record_id int not null,
action_type enum('INSERT','UPDATE','DELETE') not null,
old_values json,
new_values json,
changed_at timestamp default current_timestamp
);

create index idx_audit_table on audit_log(table_name);
create index idx_audit_record on audit_log(table_name, record_id);
create index idx_audit_changed_at on audit_log(changed_at);
create index idx_audit_action on audit_log(action_type);


-- =============================================================
-- TRIGGER 1: users — AFTER UPDATE
-- Tracks account_status, user_role, login_logout_status changes
-- =============================================================

delimiter $$
create trigger trg_users_after_update
after update on users
for each row
begin
    if old.account_status != new.account_status
       or old.user_role != new.user_role
       or old.login_logout_status != new.login_logout_status then
        insert into audit_log (table_name, record_id, action_type, old_values, new_values)
        values (
            'users',
            old.user_id,
            'UPDATE',
            json_object(
                'account_status', old.account_status,
                'user_role', old.user_role,
                'login_logout_status', old.login_logout_status,
                'email', old.user_registration_email
            ),
            json_object(
                'account_status', new.account_status,
                'user_role', new.user_role,
                'login_logout_status', new.login_logout_status,
                'email', new.user_registration_email
            )
        );
    end if;
end$$
delimiter ;


-- =============================================================
-- TRIGGER 2: users — AFTER DELETE
-- Tracks user account deletion
-- =============================================================

delimiter $$
create trigger trg_users_after_delete
after delete on users
for each row
begin
    insert into audit_log (table_name, record_id, action_type, old_values, new_values)
    values (
        'users',
        old.user_id,
        'DELETE',
        json_object(
            'first_name', old.first_name,
            'last_name', old.last_name,
            'email', old.user_registration_email,
            'account_status', old.account_status,
            'user_role', old.user_role
        ),
        null
    );
end$$
delimiter ;


-- =============================================================
-- TRIGGER 3: matches — AFTER INSERT
-- Tracks new match creation
-- =============================================================

delimiter $$
create trigger trg_matches_after_insert
after insert on matches
for each row
begin
    insert into audit_log (table_name, record_id, action_type, old_values, new_values)
    values (
        'matches',
        new.match_id,
        'INSERT',
        null,
        json_object(
            'tournament_id', new.tournament_id,
            'game_mode', new.game_mode,
            'team_a_id', new.team_a_id,
            'team_b_id', new.team_b_id,
            'match_status', new.match_status,
            'scheduled_ts', cast(new.scheduled_ts as char)
        )
    );
end$$
delimiter ;


-- =============================================================
-- TRIGGER 4: matches — AFTER UPDATE
-- Tracks match_status and winning_team_id changes
-- =============================================================

delimiter $$
create trigger trg_matches_after_update
after update on matches
for each row
begin
    if old.match_status != new.match_status
       or (old.winning_team_id is null and new.winning_team_id is not null)
       or (old.winning_team_id is not null and old.winning_team_id != new.winning_team_id) then
        insert into audit_log (table_name, record_id, action_type, old_values, new_values)
        values (
            'matches',
            old.match_id,
            'UPDATE',
            json_object(
                'match_status', old.match_status,
                'winning_team_id', ifnull(old.winning_team_id, 'null')
            ),
            json_object(
                'match_status', new.match_status,
                'winning_team_id', ifnull(new.winning_team_id, 'null')
            )
        );
    end if;
end$$
delimiter ;


-- =============================================================
-- TRIGGER 5: payments — AFTER INSERT
-- Tracks new payment transactions
-- =============================================================

delimiter $$
create trigger trg_payments_after_insert
after insert on payments
for each row
begin
    insert into audit_log (table_name, record_id, action_type, old_values, new_values)
    values (
        'payments',
        new.payment_id,
        'INSERT',
        null,
        json_object(
            'user_id', new.user_id,
            'tournament_id', new.tournament_id,
            'payment_type', new.payment_type,
            'total_amount', new.payment_processing_total_amount_inr,
            'status', new.transaction_history_status,
            'gateway', new.payment_gateway
        )
    );
end$$
delimiter ;


-- =============================================================
-- TRIGGER 6: payments — AFTER UPDATE
-- Tracks payment status changes (Success/Failed/Pending)
-- =============================================================

delimiter $$
create trigger trg_payments_after_update
after update on payments
for each row
begin
    if old.transaction_history_status != new.transaction_history_status then
        insert into audit_log (table_name, record_id, action_type, old_values, new_values)
        values (
            'payments',
            old.payment_id,
            'UPDATE',
            json_object(
                'status', old.transaction_history_status,
                'total_amount', old.payment_processing_total_amount_inr
            ),
            json_object(
                'status', new.transaction_history_status,
                'total_amount', new.payment_processing_total_amount_inr
            )
        );
    end if;
end$$
delimiter ;


-- =============================================================
-- TRIGGER 7: anticheat_cases — AFTER INSERT
-- Tracks new fraud detection case
-- =============================================================

delimiter $$
create trigger trg_anticheat_after_insert
after insert on anticheat_cases
for each row
begin
    insert into audit_log (table_name, record_id, action_type, old_values, new_values)
    values (
        'anticheat_cases',
        new.case_id,
        'INSERT',
        null,
        json_object(
            'player_id', new.player_id,
            'match_id', new.match_id,
            'detection_type', new.real_time_cheat_detection_type,
            'risk_score', new.behavior_monitoring_risk_score,
            'ban_action', new.ban_management_action
        )
    );
end$$
delimiter ;


-- =============================================================
-- TRIGGER 8: anticheat_cases — AFTER UPDATE
-- Tracks case_status and ban_action changes
-- =============================================================

delimiter $$
create trigger trg_anticheat_after_update
after update on anticheat_cases
for each row
begin
    if old.case_status != new.case_status
       or old.ban_management_action != new.ban_management_action then
        insert into audit_log (table_name, record_id, action_type, old_values, new_values)
        values (
            'anticheat_cases',
            old.case_id,
            'UPDATE',
            json_object(
                'case_status', old.case_status,
                'ban_action', old.ban_management_action,
                'risk_score', old.behavior_monitoring_risk_score
            ),
            json_object(
                'case_status', new.case_status,
                'ban_action', new.ban_management_action,
                'risk_score', new.behavior_monitoring_risk_score
            )
        );
    end if;
end$$
delimiter ;


-- =============================================================
-- TRIGGER 9: team_player_map — AFTER DELETE
-- Tracks player removal from team roster
-- =============================================================

delimiter $$
create trigger trg_tpm_after_delete
after delete on team_player_map
for each row
begin
    insert into audit_log (table_name, record_id, action_type, old_values, new_values)
    values (
        'team_player_map',
        old.team_player_map_id,
        'DELETE',
        json_object(
            'team_id', old.team_id,
            'player_id', old.player_id,
            'role', old.player_team_role,
            'is_active', old.is_active
        ),
        null
    );
end$$
delimiter ;


-- =============================================================
-- Verify all triggers
-- =============================================================

select trigger_name, event_manipulation, event_object_table, action_timing
from information_schema.triggers
where trigger_schema = 'proleague'
order by event_object_table, event_manipulation;
