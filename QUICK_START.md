# Quick Start Guide - Fix Missing Controllers

## Problem
Liquid Level Controller and Temperature Threshold Controller not showing in frontend.

## Solution (3 Steps)

### Step 1: Start MySQL Database ⚡
```bash
# XAMPP Users
# Open XAMPP Control Panel → Start MySQL

# Windows Service Users
net start MySQL80

# Docker Users
docker-compose up -d
```

### Step 2: Run Database Setup 🗄️
```bash
mysql -u root -p redesigned_iot_database < setup_threshold_controllers.sql
```

Or copy/paste the SQL from `setup_threshold_controllers.sql` into MySQL Workbench/phpMyAdmin.

### Step 3: Restart Backend Server 🔄
```bash
# PM2 Users
pm2 restart all

# Direct Run Users
npm start
```

## Verify Setup ✅

Run the verification script:
```bash
mysql -u root -p redesigned_iot_database < verify_setup.sql
```

Look for:
- ✅ 2 new actuator types created
- ✅ Actuators created for each room
- ✅ Status shows "COMPLETE"

## Test Frontend 🎨

1. Hard refresh browser (Ctrl+Shift+R or Cmd+Shift+R)
2. Navigate to Dashboard
3. You should see:
   - ✅ Fan Speed Control
   - ✅ Liquid Level Controller (NEW)
   - ✅ Temperature Threshold Controller (NEW)

## Still Not Working? 🔧

### Check Database Connection
```bash
mysql -u root -p -e "SELECT 1"
```

### Check Backend Logs
```bash
pm2 logs
# or
type logs\out.log
type logs\err.log
```

### Check API Response
```bash
curl "http://localhost:3001/api/actuators?roomCode=YOUR_ROOM_CODE"
```

### Check Frontend Console
Open browser DevTools (F12) → Console tab → Look for errors

## Files Reference 📚

- **SOLUTION_SUMMARY.md** - Complete overview
- **THRESHOLD_CONTROLLERS_FIX.md** - Detailed documentation
- **setup_threshold_controllers.sql** - Database setup script
- **verify_setup.sql** - Verification script

## Need More Help?

Read the detailed documentation in `THRESHOLD_CONTROLLERS_FIX.md`
