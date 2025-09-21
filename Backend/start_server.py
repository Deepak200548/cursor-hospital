#!/usr/bin/env python3
"""
Hospital Management System Backend Server
Run this script to start the FastAPI server
"""

import uvicorn
from main import app

if __name__ == "__main__":
    print("🏥 Starting Hospital Management System Backend...")
    print("📱 Frontend should connect to: http://localhost:8000")
    print("📚 API Documentation: http://localhost:8000/docs")
    print("🔄 Interactive API: http://localhost:8000/redoc")
    print("\n" + "="*50)
    
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
