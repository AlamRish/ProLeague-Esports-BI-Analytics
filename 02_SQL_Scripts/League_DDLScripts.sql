create database proleague;
use proleague;

create table game_mode_rules (
game_mode varchar(20)  primary key,
min_players_per_team tinyint not null,
max_players_per_team tinyint not null,
payment_level varchar(30) not null,   
description varchar(255)
);


create table users (
user_id int primary key auto_increment,
first_name varchar(50) not null,
last_name varchar(50)  not null,
user_registration_email varchar(120) not null unique,
phone varchar(15)  not null,
date_of_birth  date not null,
registration_date date  not null,
last_login_ts datetime,
login_logout_status enum('Success','Failed','Logged Out'),
profile_management_status enum('Complete','Partial','Updated'),
age_verification tinyint default 0,
account_security_method enum('OTP','Authenticator','Google','Discord','Password'),
two_factor_authentication tinyint default 0,
account_status enum('Active','Inactive','Suspended') default 'Active',
user_role enum('Player','Organizer','Sponsor','Spectator','Admin') not null,
city varchar(60),
state varchar(60),
country varchar(60) default 'India',
index idx_users_role (user_role),
index idx_users_status (account_status)
);


create table player_profiles (
player_id int primary key auto_increment,
user_id  int not null unique,
gaming_id varchar(50) not null unique,
primary_game varchar(60) not null,
skill_rating int,
ranking_tier varchar(30),
achievements int default 0,
match_history_total_matches int default 0,
match_history_total_wins int default 0,
match_history_total_losses int default 0,
statistics_kd_ratio decimal(6,2),
statistics_avg_score decimal(8,2),
statistics_mvp_count int default 0,
play_style varchar(40),
constraint fk_player_user foreign key (user_id) references users(user_id) on delete cascade,
index idx_player_game (primary_game)
);


create table teams (
team_id int primary key auto_increment,
team_name varchar(80) not null,
city varchar(60),
state varchar(60),
team_tier varchar(20),
current_game varchar(60),
captain_player_id int,
team_statistics_wins int default 0,
team_statistics_losses int default 0,
status enum('Active','Inactive','Disbanded') default 'Active',
created_date date,
constraint fk_team_captain foreign key (captain_player_id) references player_profiles(player_id) on delete set null
);


create table team_player_map (
team_player_map_id int primary key auto_increment,
team_id int not null,
player_id int not null,
player_team_role   varchar(30),          
is_active  tinyint default 1,
lineup_order tinyint,
joined_date  date,
constraint fk_tpm_team   foreign key (team_id)   references teams(team_id)   on delete cascade,
constraint fk_tpm_player foreign key (player_id) references player_profiles(player_id) on delete cascade,
unique key uq_team_player (team_id, player_id),
index idx_tpm_player (player_id)
);


create table tournaments (
tournament_id int primary key auto_increment,
create_tournament_name varchar(120) not null,
create_tournament_organizer_user_id  int not null,
game_title varchar(60) not null,
region varchar(60),
set_rules_format varchar(40),   
schedule_matches_start_ts datetime,
schedule_matches_end_ts datetime,
bracket_generation_type varchar(40),
entry_fee_per_player_inr decimal(10,2) default 0,
prize_pool_setup_inr decimal(12,2) default 0,
registration_management_status enum('Open','Closed','Live','Completed'),
participant_type  varchar(20),
event_mode  enum('Online','LAN','Hybrid'),
max_participants int,
constraint fk_tournament_organizer foreign key (create_tournament_organizer_user_id)        
references users(user_id) on delete restrict,
index idx_tournament_game (game_title)
);


create table matches (
match_id  int primary key auto_increment,
tournament_id  int not null,
game_mode varchar(20) not null,
match_status enum('Scheduled','Live','Completed','Cancelled'),
scheduled_ts datetime,
team_a_id int,
team_b_id int,
winning_team_id int,
latency_optimization_ms int,
queue_management_status varchar(30),
queue_management_wait_seconds  int,
network_provider varchar(30),
server_region varchar(40),
match_type varchar(30),   
constraint fk_match_tournament foreign key (tournament_id) references tournaments(tournament_id) on delete cascade,
constraint fk_match_game_mode  foreign key (game_mode) references game_mode_rules(game_mode),
constraint fk_match_team_a     foreign key (team_a_id) references teams(team_id) on delete set null,
constraint fk_match_team_b     foreign key (team_b_id) references teams(team_id) on delete set null,
constraint fk_match_winner     foreign key (winning_team_id) references teams(team_id) on delete set null,
index idx_match_tournament (tournament_id),
index idx_match_status (match_status)
);


create table match_team_lineup (
lineup_id int primary key auto_increment,
match_id int not null,
team_id int not null,
player_id int not null,
player_slot_no  tinyint,
lineup_role varchar(30),
is_starting_player tinyint default 1,
game_mode varchar(20),
lineup_side enum('Team A','Team B'),
constraint fk_lineup_match  foreign key (match_id)  references matches(match_id) on delete cascade,
constraint fk_lineup_team   foreign key (team_id)   references teams(team_id) on delete cascade,
constraint fk_lineup_player foreign key (player_id) references player_profiles(player_id) on delete cascade,
index idx_lineup_match (match_id),
index idx_lineup_team (team_id)
);


create table leaderboard (
leaderboard_id int primary key auto_increment,
player_id int not null,
team_id int,
season_name varchar(30),
game_title varchar(60),
global_rankings int,
regional_rankings int,
season_rankings int,
player_statistics_kd_ratio decimal(6,2),
player_statistics_total_points int,
team_rankings int,
region varchar(60),
constraint fk_lb_player foreign key (player_id) references player_profiles(player_id) on delete cascade,
constraint fk_lb_team  foreign key (team_id)   references teams(team_id) on delete set null,
index idx_lb_season (season_name)
);


create table livestreams (
stream_id int primary key auto_increment,
match_id int,
tournament_id int,
stream_platform  varchar(30),
stream_status enum('Scheduled','Live','Ended'),
stream_start_ts datetime,
video_streaming_peak_viewers int,
spectator_chat_messages int,
match_recording_available tinyint default 0,
watch_minutes bigint,
stream_session_id bigint,
constraint fk_stream_match foreign key (match_id) references matches(match_id) on delete set null,
constraint fk_stream_tournament foreign key (tournament_id) references tournaments(tournament_id) on delete cascade
);


create table payments (
payment_id int primary key auto_increment,
user_id int not null,
tournament_id int,
team_id int,
payment_type enum('Individual','Team') not null,
game_mode varchar(20),
players_count_applied tinyint default 1,
entry_fee_per_player_inr decimal(10,2),
base_amount_calculated_inr decimal(12,2),
tax_calculation_gst_inr decimal(10,2),
payment_processing_total_amount_inr decimal(12,2),
wallet_management_method varchar(30),
wallet_management_txn_type enum('Credit','Debit'),
transaction_history_status enum('Success','Failed','Pending'),
transaction_history_ts datetime,
payment_gateway varchar(30),
revenue_category varchar(30),
constraint fk_pay_user foreign key (user_id) references users(user_id) on delete cascade,
constraint fk_pay_tournament foreign key (tournament_id) references tournaments(tournament_id) on delete set null,
constraint fk_pay_team  foreign key (team_id) references teams(team_id) on delete set null,
index idx_pay_status (transaction_history_status)
);


create table anticheat_cases (
case_id int primary key auto_increment,
player_id int not null,
match_id int,
real_time_cheat_detection_type  varchar(40),
behavior_monitoring_risk_score tinyint,
device_verification tinyint,
ban_management_action enum('None','Warning','Review','Temporary','Permanent'),
fair_play_system_flag tinyint,
case_status enum('Open','Reviewed','Closed'),
detected_ts datetime,
device_type varchar(30),
constraint fk_ac_player foreign key (player_id) references player_profiles(player_id) on delete cascade,
constraint fk_ac_match  foreign key (match_id)  references matches(match_id) on delete set null
);


create table notifications (
notification_id int primary key auto_increment,
user_id int not null,
notification_type varchar(30),
related_tournament_id  int,
related_match_id int,
match_reminders varchar(60),
tournament_updates varchar(60),
results_notification varchar(60),
system_alerts varchar(60),
channel enum('In-App','SMS','Email','Push'),
sent_ts datetime,
delivery_status enum('Sent','Delivered','Opened','Failed'),
priority enum('Low','Medium','High'),
constraint fk_notif_user foreign key (user_id) references users(user_id) on delete cascade,
constraint fk_notif_tournament foreign key (related_tournament_id) references tournaments(tournament_id) on delete set null,
constraint fk_notif_match foreign key (related_match_id) references matches(match_id) on delete set null
);


create table sponsorship_campaigns (
campaign_id int primary key auto_increment,
tournament_id int,
brand_partnerships_sponsor_name varchar(80),
ad_campaigns_type varchar(30),
sponsor_banners_placement varchar(40),
brand_partnerships_tier varchar(20),
promotion_management_offer_type varchar(40),
impressions bigint,
clicks bigint,
conversions int,
campaign_cost_inr decimal(12,2),
campaign_status enum('Active','Paused','Ended'),
ctr_percent decimal(5,2),
ad_revenue_inr decimal(12,2),
sponsorship_revenue_inr decimal(12,2),
constraint fk_camp_tournament foreign key (tournament_id) references tournaments(tournament_id) on delete cascade
);


create table admin_dashboard_daily (
admin_dashboard_id int primary key auto_increment,
report_date date not null unique,
user_management_total_users int,
tournament_control_total_tournaments  int,
payment_entry_fee_revenue_inr decimal(14,2),
platform_commission_inr decimal(14,2),
sponsorship_revenue_inr decimal(14,2),
ad_revenue_inr  decimal(14,2),
revenue_tracking_total_inr decimal(14,2),
fraud_detection_cases int,
platform_analytics_daily_active_users int,
platform_analytics_live_viewers       int,
fraud_detection_risk_level enum('Low','Medium','High'),
page_views bigint,
disputes_count int
);


create table team_player_summary (
team_id  int primary key,
team_name varchar(80) not null,
players_count tinyint,
captain_player_id  int,
player_1_id int,
player_2_id int,
player_3_id int,
player_4_id int,
player_5_id int,
current_game varchar(60),
state varchar(60),
constraint fk_tps_team    foreign key (team_id) references teams(team_id) on delete cascade,
constraint fk_tps_captain foreign key (captain_player_id) references player_profiles(player_id) on delete set null,
constraint fk_tps_p1 foreign key (player_1_id) references player_profiles(player_id) on delete set null,
constraint fk_tps_p2 foreign key (player_2_id) references player_profiles(player_id) on delete set null,
constraint fk_tps_p3 foreign key (player_3_id) references player_profiles(player_id) on delete set null,
constraint fk_tps_p4 foreign key (player_4_id) references player_profiles(player_id) on delete set null,
constraint fk_tps_p5 foreign key (player_5_id) references player_profiles(player_id) on delete set null
);