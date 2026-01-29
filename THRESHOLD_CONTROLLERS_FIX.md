# Fix for Missing Liquid and Temperature Threshold Controllers

## Problem Summary
The Liquid Level Controller and Temperature Threshold Controller sections are not displaying in the frontend because the backend database is missing the required actuator type configurations.

## Root Cause
1. **Missing Actuator Types**: The database only has `fan_speed_control` actuator type configured
2. **No Actuator Instances**: No actuator records exist for liquid level and temperature threshold controllers
3. **Backend Handlers**: Socket.IO handlers were missing (now added)

## Solution Steps

### Step 1: Run the Database Setup Script

Execute the SQL script to add the missing actuator types and create actuator instances:

```bash
# Connect to your MySQL database
mysql -u root -p redesigned_iot_database < setup_threshold_controllers.sql
```

Or manually run the SQL commands in your MySQL client.

### Step 2: Verify Database Changes

Check that the actuator types were created:

```sql
SELECT * FROM actuator_types WHERE type_code IN ('liquid_level_control', 'temp_threshold_control');
```

Expected output:
```
+----+----------------------+------------------------------------------+---------------+-------------+-----------+
| id | type_code            | type_name                                | control_type  | category    | is_active |
+----+----------------------+------------------------------------------+---------------+-------------+-----------+
| X  | liquid_level_control | Liquid Level Controller                  | threshold     | environment | 1         |
| Y  | temp_threshold_control| Temperature Threshold Controller        | threshold     | environment | 1         |
+----+----------------------+------------------------------------------+---------------+-------------+-----------+
```

Check that actuators were created for your rooms:

```sql
SELECT 
    r.room_code,
    at.type_name,
    a.actuator_name,
    a.mqtt_topic,
    a.current_state
FROM actuators a
INNER JOIN actuator_types at ON a.actuator_type_id = at.id
INNER JOIN rooms r ON a.room_id = r.id
WHERE at.type_code IN ('liquid_level_control', 'temp_threshold_control')
ORDER BY r.room_code;
```

### Step 3: Restart the Backend Server

The backend code has been updated with new Socket.IO handlers. Restart your server:

```bash
# If using PM2
pm2 restart ecosystem.config.js

# Or if running directly
npm start
```

### Step 4: Verify Backend Logs

Check that the server starts without errors:

```bash
# If using PM2
pm2 logs

# Or check the log files
type logs\out.log
type logs\err.log
```

### Step 5: Test the Frontend

1. **Refresh your frontend application** (hard refresh: Ctrl+Shift+R or Cmd+Shift+R)
2. **Navigate to the Dashboard** with Environment Control
3. **Check that all three sections are now visible**:
   - ✅ Fan Speed Control
   - ✅ Liquid Level Controller (NEW)
   - ✅ Temperature Threshold Controller (NEW)

### Step 6: Test the Controllers

Try adjusting the values:

1. **Liquid Level Controller**: Should send values to MQTT topic `threshold/distance`
2. **Temperature Threshold Controller**: Should send values to MQTT topic `threshold/temp`

Monitor the backend logs to see the Socket.IO events:

```bash
pm2 logs --lines 50
```

You should see:
```
💧 [Socket.IO] setLiquidThreshold event received from [username]
✅ Published to MQTT topic: threshold/distance
✅ Liquid threshold control completed successfully

🌡️ [Socket.IO] setTempThreshold event received from [username]
✅ Published to MQTT topic: threshold/temp
✅ Temperature threshold control completed successfully
```

## Frontend Integration

Your frontend should emit these Socket.IO events:

### Liquid Level Controller
```javascript
socket.emit('setLiquidThreshold', {
  roomCode: 'sensor-room',  // Your room code
  threshold: 50              // Value between 0-100
});

// Listen for response
socket.on('liquidThresholdSuccess', (data) => {
  console.log('Liquid threshold updated:', data);
});

socket.on('liquidThresholdError', (error) => {
  console.error('Error:', error.message);
});
```

### Temperature Threshold Controller
```javascript
socket.emit('setTempThreshold', {
  roomCode: 'sensor-room',  // Your room code
  threshold: 22.5           // Value between -50 and 100
});

// Listen for response
socket.on('tempThresholdSuccess', (data) => {
  console.log('Temperature threshold updated:', data);
});

socket.on('tempThresholdError', (error) => {
  console.error('Error:', error.message);
});
```

## API Endpoints

The existing `/api/actuators` endpoint will now return all three actuator types:

```javascript
// GET /api/actuators?roomCode=sensor-room
{
  "status": "success",
  "actuators": [
    {
      "id": 1,
      "actuator_type_code": "fan_speed_control",
      "actuator_name": "Fan Speed Controller",
      "mqtt_topic": "fan/speed",
      "current_state": "50"
    },
    {
      "id": 2,
      "actuator_type_code": "liquid_level_control",
      "actuator_name": "Liquid Level Controller",
      "mqtt_topic": "threshold/distance",
      "current_state": "50"
    },
    {
      "id": 3,
      "actuator_type_code": "temp_threshold_control",
      "actuator_name": "Temperature Threshold Controller",
      "mqtt_topic": "threshold/temp",
      "current_state": "22"
    }
  ]
}
```

## Troubleshooting

### Controllers Still Not Showing

1. **Check database connection**:
   ```sql
   SELECT COUNT(*) FROM actuators WHERE actuator_type_id IN (
     SELECT id FROM actuator_types WHERE type_code IN ('liquid_level_control', 'temp_threshold_control')
   );
   ```
   Should return a count > 0

2. **Check API response**:
   ```bash
   curl -H "Authorization: Bearer YOUR_JWT_TOKEN" \
        "http://localhost:3001/api/actuators?roomCode=YOUR_ROOM_CODE"
   ```

3. **Check frontend console** for errors

4. **Verify room_code** matches between frontend and database:
   ```sql
   SELECT id, room_code, room_name FROM rooms WHERE user_id = YOUR_USER_ID;
   ```

### MQTT Not Publishing

1. **Check MQTT connection** in backend logs
2. **Verify MQTT topics** in actuators table match your MQTT broker configuration
3. **Test MQTT manually**:
   ```bash
   # Subscribe to topics
   mosquitto_sub -h YOUR_MQTT_HOST -t "threshold/#" -v
   
   # Publish test message
   mosquitto_pub -h YOUR_MQTT_HOST -t "threshold/distance" -m "50"
   ```

### Database Errors

If you get duplicate key errors, the actuators might already exist. Check:

```sql
SELECT * FROM actuators WHERE mqtt_topic IN ('threshold/distance', 'threshold/temp');
```

If they exist but are inactive:

```sql
UPDATE actuators SET is_active = 1 
WHERE mqtt_topic IN ('threshold/distance', 'threshold/temp');
```

## Files Modified

1. **src/utils/socketio/socketioHandler.js** - Added Socket.IO handlers for liquid and temperature threshold controllers
2. **setup_threshold_controllers.sql** - Database setup script (NEW)
3. **THRESHOLD_CONTROLLERS_FIX.md** - This documentation (NEW)

## Next Steps

After completing these steps:

1. ✅ Both controllers should be visible in the frontend
2. ✅ Adjusting values should update the database
3. ✅ MQTT messages should be published to the correct topics
4. ✅ Real-time updates should work via Socket.IO

If you still have issues, check the server logs and provide the error messages for further assistance.
