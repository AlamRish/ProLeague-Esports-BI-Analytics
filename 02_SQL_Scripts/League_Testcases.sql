use proleague;

-- ROW COUNT VALIDATION 

-- TC-001
select 'TC-001' as test_id, 'game_mode_rules row count' as test_name,
    case when count(*) = 4 then 'PASS' else 'FAIL' end as result,
    count(*) as actual_count, 4 as expected_count
from game_mode_rules;


-- TC-002
select 'TC-002' as test_id, 'users row count' as test_name,
    case when count(*) = 1200 then 'PASS' else 'FAIL' end as result,
    count(*) as actual_count, 1200 as expected_count
from users;
-- TC-003
select 'TC-003' as test_id, 'player_profiles row count' as test_name,
    case when count(*) = 500 then 'PASS' else 'FAIL' end as result,
    count(*) as actual_count, 500 as expected_count
from player_profiles;
-- TC-004
select 'TC-004' as test_id, 'teams row count' as test_name,
    case when count(*) = 100 then 'PASS' else 'FAIL' end as result,
    count(*) as actual_count, 100 as expected_count
from teams;
-- TC-005
select 'TC-005' as test_id, 'team_player_map row count' as test_name,
    case when count(*) = 500 then 'PASS' else 'FAIL' end as result,
    count(*) as actual_count, 500 as expected_count
from team_player_map;


-- PRIMARY KEY UNIQUENESS

-- TC-006
select 'TC-006' as test_id, 'users PK unique' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as duplicate_count
from (select user_id from users group by user_id having count(*) > 1) dup;
-- TC-007
select 'TC-007' as test_id, 'player_profiles PK unique' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as duplicate_count
from (select player_id from player_profiles group by player_id having count(*) > 1) dup;

-- TC-008
select 'TC-008' as test_id, 'matches PK unique' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as duplicate_count
from (select match_id from matches group by match_id having count(*) > 1) dup;

-- TC-009
select 'TC-009' as test_id, 'payments PK unique' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as duplicate_count
from (select payment_id from payments group by payment_id having count(*) > 1) dup;



-- VIEW VALIDATION 

select 'TC-010' as test_id, 'vw_team_roster returns all teams' as test_name,
    case when count(*) = (select count(*) from teams) then 'PASS' else 'FAIL' end as result,
    count(*) as view_count,
    (select count(*) from teams) as table_count
from vw_team_roster_summary;

select 'TC-012' as test_id, 'vw_match_results returns all matches' as test_name,
    case when count(*) = (select count(*) from matches) then 'PASS' else 'FAIL' end as result,
    count(*) as view_count,
    (select count(*) from matches) as table_count
from vw_match_results;

select 'TC-013' as test_id, 'vw_player_performance returns all players' as test_name,
    case when count(*) = (select count(*) from player_profiles) then 'PASS' else 'FAIL' end as result,
    count(*) as view_count,
    (select count(*) from player_profiles) as table_count
from vw_player_performance;


-- FOREIGN KEY ORPHAN CHECKS (10 tests)

select 'TC-014' as test_id, 'player->user FK valid' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as orphan_count
from player_profiles pp left join users u on pp.user_id = u.user_id
where u.user_id is null;


select 'TC-015' as test_id, 'team->captain FK valid' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as orphan_count
from teams t left join player_profiles pp on t.captain_player_id = pp.player_id
where t.captain_player_id is not null and pp.player_id is null;


select 'TC-016' as test_id, 'tpm->team FK valid' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result,
    count(*) as orphan_count
from team_player_map tpm left join teams t on tpm.team_id = t.team_id
where t.team_id is null;