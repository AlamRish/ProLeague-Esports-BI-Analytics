use proleague;

create table stg_user_management (
stg_row_id int primary key auto_increment,
user_id varchar(255),
first_name varchar(255),
last_name varchar(255),
user_registration_email varchar(255),
phone varchar(255),
date_of_birth varchar(255),
registration_date varchar(255),
last_login_ts  varchar(255),
login_logout_status varchar(255),
profile_management_status varchar(255),
age_verification varchar(255),
account_security_method varchar(255),
two_factor_authentication varchar(255),
account_status varchar(255),
user_role varchar(255),
city varchar(255),
state varchar(255),
country  varchar(255),
stg_loaded_ts  timestamp default current_timestamp
);



create table stg_player_profiles (
    stg_row_id int primary key auto_increment,
    player_id varchar(255),
    user_id varchar(255),
    gaming_id varchar(255),
    primary_game varchar(255),
    skill_rating varchar(255),
    ranking_tier varchar(255),
    achievements varchar(255),
    match_history_total_matches varchar(255),
    match_history_total_wins varchar(255),
    match_history_total_losses varchar(255),
    statistics_kd_ratio varchar(255),
    statistics_avg_score varchar(255),
    statistics_mvp_count varchar(255),
    play_style varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_team_management (
    stg_row_id     int primary key auto_increment,
    team_id varchar(255),
    team_name varchar(255),
    city varchar(255),
    state varchar(255),
    team_tier varchar(255),
    current_game varchar(255),
    captain_player_id varchar(255),
    team_statistics_wins varchar(255),
    team_statistics_losses varchar(255),
    status varchar(255),
    created_date varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_team_player_map (
    stg_row_id     int primary key auto_increment,
    team_player_map_id varchar(255),
    team_id varchar(255),
    player_id varchar(255),
    player_team_role varchar(255),
    is_active varchar(255),
    lineup_order varchar(255),
    joined_date varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);



create table stg_team_player_summary (
    stg_row_id     int primary key auto_increment,
    team_id varchar(255),
    team_name varchar(255),
    players_count varchar(255),
    captain_player_id varchar(255),
    player_1_id varchar(255),
    player_2_id varchar(255),
    player_3_id varchar(255),
    player_4_id varchar(255),
    player_5_id varchar(255),
    current_game varchar(255),
    state varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_game_mode_rules (
    stg_row_id  int primary key auto_increment,
    game_mode varchar(255),
    min_players_per_team varchar(255),
    max_players_per_team varchar(255),
    payment_level varchar(255),
    description varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_tournament_management (
    stg_row_id int primary key auto_increment,
    tournament_id varchar(255),
    create_tournament_name varchar(255),
    create_tournament_organizer_user_id varchar(255),
    game_title varchar(255),
    region varchar(255),
    set_rules_format varchar(255),
    schedule_matches_start_ts varchar(255),
    schedule_matches_end_ts varchar(255),
    bracket_generation_type varchar(255),
    entry_fee_per_player_inr varchar(255),
    prize_pool_setup_inr varchar(255),
    registration_management_status varchar(255),
    participant_type varchar(255),
    event_mode varchar(255),
    max_participants varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_matchmaking_system (
    stg_row_id  int primary key auto_increment,
    match_id varchar(255),
    tournament_id varchar(255),
    game_mode varchar(255),
    match_status varchar(255),
    scheduled_ts varchar(255),
    team_a_id varchar(255),
    team_b_id varchar(255),
    winning_team_id varchar(255),
    latency_optimization_ms varchar(255),
    queue_management_status varchar(255),
    queue_management_wait_seconds varchar(255),
    network_provider varchar(255),
    server_region varchar(255),
    match_type varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_match_team_lineup (
    stg_row_id  int primary key auto_increment,
    lineup_id varchar(255),
    match_id varchar(255),
    team_id varchar(255),
    player_id varchar(255),
    player_slot_no varchar(255),
    lineup_role varchar(255),
    is_starting_player varchar(255),
    game_mode varchar(255),
    lineup_side varchar(255),
    stg_loaded_ts timestamp default current_timestamp
);


create table stg_leaderboard_system (
    stg_row_id int primary key auto_increment,
    leaderboard_id varchar(255),
    player_id varchar(255),
    team_id varchar(255),
    season_name varchar(255),
    game_title varchar(255),
    global_rankings varchar(255),
    regional_rankings varchar(255),
    season_rankings varchar(255),
    player_statistics_kd_ratio varchar(255),
    player_statistics_total_points varchar(255),
    team_rankings varchar(255),
    region varchar(255),
    stg_loaded_ts timestamp default current_timestamp
);


create table stg_livestream (
    stg_row_id int primary key auto_increment,
    stream_id varchar(255),
    match_id varchar(255),
    tournament_id varchar(255),
    stream_platform varchar(255),
    stream_status varchar(255),
    stream_start_ts varchar(255),
    video_streaming_peak_viewers varchar(255),
    spectator_chat_messages varchar(255),
    match_recording_available varchar(255),
    watch_minutes varchar(255),
    stream_session_id varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_prize_payments_system (
    stg_row_id int primary key auto_increment,
    payment_id varchar(255),
    user_id varchar(255),
    tournament_id varchar(255),
    team_id varchar(255),
    payment_type varchar(255),
    game_mode  varchar(255),
    players_count_applied varchar(255),
    entry_fee_per_player_inr varchar(255),
    base_amount_calculated_inr varchar(255),
    tax_calculation_gst_inr varchar(255),
    payment_processing_total_amount_inr varchar(255),
    wallet_management_method varchar(255),
    wallet_management_txn_type varchar(255),
    transaction_history_status varchar(255),
    transaction_history_ts varchar(255),
    payment_gateway varchar(255),
    revenue_category varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);

create table stg_anticheat_system (
    stg_row_id  int primary key auto_increment,
    case_id varchar(255),
    player_id varchar(255),
    match_id varchar(255),
    real_time_cheat_detection_type varchar(255),
    behavior_monitoring_risk_score varchar(255),
    device_verification varchar(255),
    ban_management_action varchar(255),
    fair_play_system_flag varchar(255),
    case_status varchar(255),
    detected_ts varchar(255),
    device_type varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_notification_system (
    stg_row_id  int primary key auto_increment,
    notification_id varchar(255),
    user_id varchar(255),
    notification_type varchar(255),
    related_tournament_id varchar(255),
    related_match_id varchar(255),
    match_reminders varchar(255),
    tournament_updates varchar(255),
    results_notification varchar(255),
    system_alerts varchar(255),
    channel varchar(255),
    sent_ts varchar(255),
    delivery_status varchar(255),
    priority varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_admin_dashboard (
    stg_row_id  int primary key auto_increment,
    admin_dashboard_id varchar(255),
    report_date varchar(255),
    user_management_total_users varchar(255),
    tournament_control_total_tournaments varchar(255),
    payment_entry_fee_revenue_inr varchar(255),
    platform_commission_inr varchar(255),
    sponsorship_revenue_inr varchar(255),
    ad_revenue_inr varchar(255),
    revenue_tracking_total_inr varchar(255),
    fraud_detection_cases varchar(255),
    platform_analytics_daily_active_users varchar(255),
    platform_analytics_live_viewers varchar(255),
    fraud_detection_risk_level varchar(255),
    page_views varchar(255),
    disputes_count varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);


create table stg_sponsorship_advertising (
    stg_row_id  int primary key auto_increment,
    campaign_id varchar(255),
    tournament_id varchar(255),
    brand_partnerships_sponsor_name varchar(255),
    ad_campaigns_type varchar(255),
    sponsor_banners_placement varchar(255),
    brand_partnerships_tier varchar(255),
    promotion_management_offer_type varchar(255),
    impressions varchar(255),
    clicks varchar(255),
    conversions varchar(255),
    campaign_cost_inr varchar(255),
    campaign_status varchar(255),
    ctr_percent varchar(255),
    ad_revenue_inr varchar(255),
    sponsorship_revenue_inr varchar(255),
    stg_loaded_ts  timestamp default current_timestamp
);