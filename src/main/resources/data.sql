-- Clean up existing data
DELETE FROM auth_user_has_role;
DELETE FROM auth_user_permission;
DELETE FROM auth_user_restricted_permission;
DELETE FROM auth_role_has_permission;
DELETE FROM auth_user;
DELETE FROM auth_roles;
DELETE FROM auth_permission;

-- Reset sequences
ALTER SEQUENCE auth_user_id_seq RESTART WITH 1;
ALTER SEQUENCE auth_roles_id_seq RESTART WITH 1;
ALTER SEQUENCE auth_permission_id_seq RESTART WITH 1;

-- Insert Permissions
INSERT INTO auth_permission (id, permission_name, description) VALUES 
(1, 'USER_READ', 'Read user information'),
(2, 'USER_WRITE', 'Modify user information'),
(3, 'USER_DELETE', 'Delete user'),
(4, 'ADMIN_ACCESS', 'Access admin dashboard'),
(5, 'CLIENT_REGISTER', 'Register new OAuth2 clients');

-- Insert Roles
INSERT INTO auth_roles (id, role_name) VALUES 
(1, 'ROLE_USER'),
(2, 'ROLE_ADMIN'),
(3, 'ROLE_CLIENT_MANAGER');

-- Insert Role Permissions
INSERT INTO auth_role_has_permission (role_id, permission_id) VALUES 
(1, 1),  -- Users can read their own info
(2, 1),  -- Admins can read all user info
(2, 2),  -- Admins can modify user info
(2, 3),  -- Admins can delete users
(2, 4),  -- Admins can access admin dashboard
(3, 5);  -- Client managers can register clients

-- Insert Users with BCrypt passwords (all passwords are 'Password123!')
INSERT INTO auth_user (
    id, 
    user_name, 
    password_hash, 
    status, 
    full_name, 
    email, 
    creation_date, 
    modification_date
) VALUES 
(1, 'admin', '{bcrypt}$2a$10$GRLdNijSQMUvl/au9ofL.eDwmoohzzS7.rmNSJZ.0FxO/BTk76klW', 'ACTIVE', 'System Administrator', 'admin@example.com', NOW(), NOW()),
(2, 'user', '{bcrypt}$2a$10$GRLdNijSQMUvl/au9ofL.eDwmoohzzS7.rmNSJZ.0FxO/BTk76klW', 'ACTIVE', 'Regular User', 'user@example.com', NOW(), NOW()),
(3, 'client_manager', '{bcrypt}$2a$10$GRLdNijSQMUvl/au9ofL.eDwmoohzzS7.rmNSJZ.0FxO/BTk76klW', 'ACTIVE', 'Client Registration Manager', 'client_manager@example.com', NOW(), NOW());

-- Assign User Roles
INSERT INTO auth_user_has_role (user_id, role_id) VALUES 
(1, 2),  -- admin gets ADMIN role
(2, 1),  -- user gets USER role
(3, 3);  -- client_manager gets CLIENT_MANAGER role

-- User Specific Permissions (optional, demonstrates fine-grained access)
INSERT INTO auth_user_permission (user_id, permission_id) VALUES 
(1, 4),  -- admin explicitly gets admin dashboard access
(3, 5);  -- client manager can register clients

-- User Restricted Permissions (optional, demonstrates permission restriction)
INSERT INTO auth_user_restricted_permission (user_id, permission_id) VALUES 
(2, 3);  -- regular users cannot delete users