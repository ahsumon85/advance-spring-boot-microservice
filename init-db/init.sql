-- Create databases
CREATE DATABASE IF NOT EXISTS spring_rest CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS product_service CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS sales_service CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE spring_rest;

-- OAuth2 client details
CREATE TABLE IF NOT EXISTS oauth_client_details (
  client_id VARCHAR(255) NOT NULL,
  client_secret VARCHAR(255) NOT NULL,
  web_server_redirect_uri VARCHAR(2048) DEFAULT NULL,
  scope VARCHAR(255) DEFAULT NULL,
  access_token_validity INT(11) DEFAULT NULL,
  refresh_token_validity INT(11) DEFAULT NULL,
  resource_ids VARCHAR(1024) DEFAULT NULL,
  authorized_grant_types VARCHAR(1024) DEFAULT NULL,
  authorities VARCHAR(1024) DEFAULT NULL,
  additional_information VARCHAR(4096) DEFAULT NULL,
  autoapprove VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (client_id)
);

-- OAuth2 token store (required by JdbcTokenStore)
CREATE TABLE IF NOT EXISTS oauth_access_token (
  token_id VARCHAR(255),
  token MEDIUMBLOB,
  authentication_id VARCHAR(255) NOT NULL,
  user_name VARCHAR(255),
  client_id VARCHAR(255),
  authentication MEDIUMBLOB,
  refresh_token VARCHAR(255),
  PRIMARY KEY (authentication_id)
);

CREATE TABLE IF NOT EXISTS oauth_refresh_token (
  token_id VARCHAR(255),
  token MEDIUMBLOB,
  authentication MEDIUMBLOB
);

-- Permission table
CREATE TABLE IF NOT EXISTS permission (
  id INT(11) NOT NULL AUTO_INCREMENT,
  name VARCHAR(512) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY name (name)
);

-- Role table
CREATE TABLE IF NOT EXISTS role (
  id INT(11) NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY name (name)
);

-- User table
CREATE TABLE IF NOT EXISTS user (
  id INT(11) NOT NULL AUTO_INCREMENT,
  username VARCHAR(100) NOT NULL,
  password VARCHAR(1024) NOT NULL,
  email VARCHAR(1024) NOT NULL,
  enabled TINYINT(4) NOT NULL,
  accountNonExpired TINYINT(4) NOT NULL,
  credentialsNonExpired TINYINT(4) NOT NULL,
  accountNonLocked TINYINT(4) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY username (username)
);

-- Permission-Role join table
CREATE TABLE IF NOT EXISTS permission_role (
  permission_id INT(11) DEFAULT NULL,
  role_id INT(11) DEFAULT NULL,
  KEY permission_id (permission_id),
  KEY role_id (role_id),
  CONSTRAINT permission_role_ibfk_1 FOREIGN KEY (permission_id) REFERENCES permission (id),
  CONSTRAINT permission_role_ibfk_2 FOREIGN KEY (role_id) REFERENCES role (id)
);

-- Role-User join table
CREATE TABLE IF NOT EXISTS role_user (
  role_id INT(11) DEFAULT NULL,
  user_id INT(11) DEFAULT NULL,
  KEY role_id (role_id),
  KEY user_id (user_id),
  CONSTRAINT role_user_ibfk_1 FOREIGN KEY (role_id) REFERENCES role (id),
  CONSTRAINT role_user_ibfk_2 FOREIGN KEY (user_id) REFERENCES user (id)
);

-- Initial data: OAuth2 client (mobile/pin) with resource_ids including 'microservice'
INSERT IGNORE INTO oauth_client_details
  (client_id, client_secret, web_server_redirect_uri, scope, access_token_validity,
   refresh_token_validity, resource_ids, authorized_grant_types, additional_information)
VALUES
  ('mobile',
   '{bcrypt}$2a$10$gPhlXZfms0EpNHX0.HHptOhoFD1AoxSr/yUIdTqA8vtjeP4zi0DDu',
   'http://localhost:8080/code',
   'READ,WRITE',
   3600,
   10000,
   'microservice,inventory,payment',
   'authorization_code,password,refresh_token,implicit',
   '{}');

-- Permissions
INSERT IGNORE INTO permission (id, name) VALUES (1, 'create_profile');
INSERT IGNORE INTO permission (id, name) VALUES (2, 'read_profile');
INSERT IGNORE INTO permission (id, name) VALUES (3, 'update_profile');
INSERT IGNORE INTO permission (id, name) VALUES (4, 'delete_profile');

-- Roles
INSERT IGNORE INTO role (id, name) VALUES (1, 'ROLE_admin');
INSERT IGNORE INTO role (id, name) VALUES (2, 'ROLE_editor');
INSERT IGNORE INTO role (id, name) VALUES (3, 'ROLE_operator');

-- Permission-Role mappings
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (1, 1);
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (2, 1);
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (3, 1);
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (4, 1);
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (2, 2);
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (3, 2);
INSERT IGNORE INTO permission_role (permission_id, role_id) VALUES (2, 3);

-- Users (admin/admin, ahasan/ahasan, user/user)
INSERT IGNORE INTO user (id, username, password, email, enabled, accountNonExpired, credentialsNonExpired, accountNonLocked)
VALUES (1, 'admin', '{bcrypt}$2a$12$xVEzhL3RTFP1WCYhS4cv5ecNZIf89EnOW4XQczWHNB/Zi4zQAnkuS', 'habibsumoncse2@gmail.com', 1, 1, 1, 1);
INSERT IGNORE INTO user (id, username, password, email, enabled, accountNonExpired, credentialsNonExpired, accountNonLocked)
VALUES (2, 'ahasan', '{bcrypt}$2a$12$DGs/1IptlFg0szj.3PttmeC8swHZs/pZ6YEKng4Cl1l2woMtkNhvi', 'habibsumoncse2@gmail.com', 1, 1, 1, 1);
INSERT IGNORE INTO user (id, username, password, email, enabled, accountNonExpired, credentialsNonExpired, accountNonLocked)
VALUES (3, 'user', '{bcrypt}$2a$12$udISUXbLy9ng5wuFsrCMPeQIYzaKtAEXNJqzeprSuaty86N4m6emW', 'habibsumoncse2@gmail.com', 1, 1, 1, 1);

-- Role-User mappings
INSERT IGNORE INTO role_user (role_id, user_id) VALUES (1, 1);
INSERT IGNORE INTO role_user (role_id, user_id) VALUES (2, 2);
INSERT IGNORE INTO role_user (role_id, user_id) VALUES (3, 3);
