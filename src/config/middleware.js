// const express = require("express");
// const morgan = require("morgan");
// const cors = require("cors");

// const setupMiddleware = (app) => {
//     app.use(
//         cors({
//             origin: ["http://192.168.88.36:5173", "http://localhost:5173", "http://localhost:3000", "http://192.168.88.36:3000", "http://localhost:5000", 'http://100.112.63.77:3000'],
//             credentials: true,
//             methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
//             allowedHeaders: ["Content-Type", "Authorization"],
//         })
//     );

//     app.use(morgan("dev"));
//     app.use(express.urlencoded({ extended: true }));
//     app.use(express.json({ limit: "50mb", extended: true }));
// };

// module.exports = { setupMiddleware };
const express = require("express");
const morgan = require("morgan");
const cors = require("cors");

const setupMiddleware = (app) => {
    // ✅ CORS Configuration - MUST MATCH Socket.IO CORS
    app.use(
        cors({
            origin: [
                // Local development
                "http://localhost:5173",
                "http://localhost:3000",
                "http://localhost:5000",
                "http://192.168.88.36:5173",
                "http://192.168.88.36:3000",
                "http://100.112.63.77:3000",

                // ✅ CRITICAL FIX - Production domains
                "https://bdtmp.ultra-x.jp",
                "http://bdtmp.ultra-x.jp",

                // ✅ ADD YOUR FRONTEND DOMAIN HERE
                // যদি frontend আলাদা domain এ host করা হয়
                // "https://your-frontend-domain.com"
            ],
            credentials: true,
            methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS", "PATCH"],
            allowedHeaders: ["Content-Type", "Authorization", "X-Requested-With"],
            exposedHeaders: ["Content-Range", "X-Content-Range"],
            maxAge: 86400 // 24 hours
        })
    );

    // ✅ Trust proxy - CRITICAL for HTTPS behind reverse proxy
    app.set('trust proxy', 1);

    app.use(morgan("dev"));
    app.use(express.urlencoded({ extended: true }));
    app.use(express.json({ limit: "50mb", extended: true }));

    // ✅ Additional security headers
    app.use((req, res, next) => {
        // Security headers
        res.setHeader('X-Content-Type-Options', 'nosniff');
        res.setHeader('X-Frame-Options', 'SAMEORIGIN');
        res.setHeader('X-XSS-Protection', '1; mode=block');

        // ✅ CRITICAL - Allow WebSocket upgrade
        res.setHeader('Access-Control-Allow-Private-Network', 'true');

        next();
    });

    // ✅ Health check endpoint (useful for load balancers)
    app.get('/health', (req, res) => {
        res.status(200).json({
            status: 'ok',
            timestamp: new Date().toISOString(),
            uptime: process.uptime()
        });
    });

    // ✅ Test CORS endpoint
    app.get('/api/test', (req, res) => {
        res.json({
            message: 'CORS is working',
            origin: req.headers.origin,
            timestamp: new Date().toISOString()
        });
    });
};

module.exports = { setupMiddleware };