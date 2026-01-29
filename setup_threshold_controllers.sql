-- ============================================
-- Setup Script for Liquid and Temperature Threshold Controllers
-- ============================================
-- This script adds the missing actuator types and creates actuator instances
-- for liquid level and temperature threshold controllers

-- Step 1: Add missing actuator types to actuator_types table
-- ============================================

INSERT INTO actuator_types (type_code, type_name, description, control_type, category, is_active) 
VALUES 
('liquid_level_control', 'Liquid Level Controller', 'Controls liquid level threshold via distance sensor', 'threshold', 'environment', 1),
('temp_threshold_control', 'Temperature Threshold Controller', 'Controls temperature threshold for alerts', 'threshold', 'environment', 1)
ON DUPLICATE KEY UPDATE 
    type_name = VALUES(type_name),
    description = VALUES(description),
    is_active = 1;

-- Verify actuator types were created
SELECT * FROM actuator_types WHERE type_code IN ('liquid_level_control', 'temp_threshold_control');

-- Step 2: Create actuator instances for each room
-- ============================================
-- IMPORTANT: Replace YOUR_USER_ID with your actual user ID
-- You can find your user ID by running: SELECT id, username FROM users;

-- First, check your rooms:
-- SELECT id, room_code, room_name FROM rooms WHERE user_id = YOUR_USER_ID;

-- Example: Create actuators for a specific room
-- Replace ROOM_ID with the actual room ID from the query above
-- Replace YOUR_USER_ID with your actual user ID

/*
INSERT INTO actuators 
(user_id, room_id, actuator_type_id, actuator_code, actuator_name, mqtt_topic, is_active, current_state) 
VALUES 
(YOUR_USER_ID, ROOM_ID, 
 (SELECT id FROM actuator_types WHERE type_code = 'liquid_level_control'), 
 'LIQUID_CTRL_001', 
 'Liquid Level Controller', 
 'threshold/distance', 
 1, 
 '50'),
(YOUR_USER_ID, ROOM_ID, 
 (SELECT id FROM actuator_types WHERE type_code = 'temp_threshold_control'), 
 'TEMP_CTRL_001', 
 'Temperature Threshold Controller', 
 'threshold/temp', 
 1, 
 '22');
*/

-- Step 3: Create actuators for ALL rooms automatically
-- ============================================
-- This will create both controllers for every active room

-- Liquid Level Controllers
INSERT INTO actuators 
(user_id, room_id, actuator_type_id, actuator_code, actuator_name, mqtt_topic, is_active, current_state)
SELECT 
    r.user_id,
    r.id,
    (SELECT id FROM actuator_types WHERE type_code = 'liquid_level_control'),
    CONCAT('LIQUID_CTRL_', r.id),
    CONCAT('Liquid Level Controller - ', r.room_name),
    'threshold/distance',
    1,
    '50'
FROM rooms r
WHERE r.is_active = 1
AND NOT EXISTS (
    SELECT 1 FROM actuators a 
    WHERE a.room_id = r.id 
    AND a.actuator_type_id = (SELECT id FROM actuator_types WHERE type_code = 'liquid_level_control')
);

-- Temperature Threshold Controllers
INSERT INTO actuators 
(user_id, room_id, actuator_type_id, actuator_code, actuator_name, mqtt_topic, is_active, current_state)
SELECT 
    r.user_id,
    r.id,
    (SELECT id FROM actuator_types WHERE type_code = 'temp_threshold_control'),
    CONCAT('TEMP_CTRL_', r.id),
    CONCAT('Temperature Threshold Controller - ', r.room_name),
    'threshold/temp',
    1,
    '22'
FROM rooms r
WHERE r.is_active = 1
AND NOT EXISTS (
    SELECT 1 FROM actuators a 
    WHERE a.room_id = r.id 
    AND a.actuator_type_id = (SELECT id FROM actuator_types WHERE type_code = 'temp_threshold_control')
);

-- Step 4: Verify the actuators were created
-- ============================================

SELECT 
    r.room_code,
    r.room_name,
    at.type_name,
    a.actuator_name,
    a.mqtt_topic,
    a.current_state,
    a.is_active
FROM actuators a
INNER JOIN actuator_types at ON a.actuator_type_id = at.id
INNER JOIN rooms r ON a.room_id = r.id
WHERE at.type_code IN ('liquid_level_control', 'temp_threshold_control')
ORDER BY r.room_code, at.type_code;

-- Step 5: Check all actuators for a specific room
-- ============================================
-- Replace 'YOUR_ROOM_CODE' with your actual room code (e.g., 'sensor-room')

/*
SELECT 
    a.id,
    a.actuator_code,
    a.actuator_name,
    at.type_code,
    at.type_name,
    a.mqtt_topic,
    a.current_state,
    a.is_active
FROM actuators a
INNER JOIN actuator_types at ON a.actuator_type_id = at.id
INNER JOIN rooms r ON a.room_id = r.id
WHERE r.room_code = 'YOUR_ROOM_CODE'
ORDER BY at.type_code;
*/
