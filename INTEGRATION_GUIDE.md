# Hospital Management System - Frontend-Backend Integration

## 🚀 Quick Start

### Backend Setup

1. **Navigate to Backend directory:**
   ```bash
   cd Backend
   ```

2. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Start MongoDB:**
   - Make sure MongoDB is running on `localhost:27017`
   - Or update the connection string in `main.py` if using a different setup

4. **Start the FastAPI server:**
   ```bash
   python start_server.py
   ```
   
   The server will start at `http://localhost:8000`

### Frontend Setup

1. **Navigate to Frontend directory:**
   ```bash
   cd Frontend/myapp
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter packages get
   ```

3. **Run the Flutter app:**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### Backend Configuration

- **API Base URL**: `http://localhost:8000`
- **CORS**: Enabled for all origins (change in production)
- **Database**: MongoDB on `localhost:27017`
- **Authentication**: JWT tokens with 30-minute expiration

### Frontend Configuration

- **API Service**: Located in `lib/services/api_service.dart`
- **State Management**: Provider pattern with `AuthProvider` and `ClinicProvider`
- **Models**: Data models in `lib/models/api_models.dart`

## 📱 Features Integrated

### ✅ Authentication Flow
- Phone number input with country selection
- OTP verification via WhatsApp (using pywhatkit)
- JWT token management
- Automatic token refresh and logout

### ✅ Clinic Management
- Real-time clinic data fetching
- Filter by specialty, distance, availability
- Search functionality
- Clinic details and booking

### ✅ Appointment System
- Book appointments with conflict detection
- Doctor approval workflow
- Status tracking (Booked → Approved → Completed)

### ✅ User Interface
- Modern, animated UI with smooth transitions
- Responsive design for mobile devices
- Error handling with user-friendly messages
- Loading states and progress indicators

## 🔌 API Endpoints

### Authentication
- `POST /send-otp/` - Send OTP to phone number
- `POST /verify-otp/` - Verify OTP and get JWT token
- `GET /protected-route` - Test authenticated route

### Clinics
- `GET /clinics/` - Get all clinics (public endpoint)

### Patients
- `GET /patients/` - Get all patients
- `GET /patients/{id}` - Get specific patient
- `POST /patients/` - Create new patient

### Doctors
- `GET /doctors/` - Get all doctors
- `GET /doctors/{id}` - Get specific doctor
- `POST /doctors/` - Create new doctor

### Appointments
- `GET /appointments/` - Get all appointments
- `GET /appointments/{id}` - Get specific appointment
- `POST /book_appointment/` - Book new appointment
- `POST /approve_appointment/` - Approve appointment

## 🛠️ Development Notes

### Backend Development
- Uses FastAPI with automatic API documentation
- MongoDB integration with PyMongo
- JWT authentication with python-jose
- WhatsApp integration for OTP (pywhatkit)

### Frontend Development
- Flutter with Provider state management
- HTTP client with Dio for API calls
- SharedPreferences for token storage
- Modern Material Design UI

### Error Handling
- Backend: HTTP status codes with detailed error messages
- Frontend: User-friendly error messages with retry options
- Network error handling with offline support

## 🔒 Security Considerations

### Production Setup
1. **Change CORS origins** in `main.py` to your frontend domain
2. **Use environment variables** for sensitive data (SECRET_KEY, database URL)
3. **Enable HTTPS** for both frontend and backend
4. **Implement rate limiting** for OTP endpoints
5. **Add input validation** and sanitization
6. **Use proper JWT secret** (not the default one)

### Environment Variables
Create a `.env` file in the Backend directory:
```
SECRET_KEY=your-super-secret-jwt-key
DATABASE_URL=mongodb://localhost:27017
WHATSAPP_PHONE=your-whatsapp-phone-number
```

## 📊 Database Schema

### Collections
- **patients**: Patient information and medical history
- **doctors**: Doctor profiles and schedules
- **appointments**: Appointment bookings and status

### Sample Data
The backend includes sample data for testing. Check `main.py` for example patient and doctor documents.

## 🚨 Troubleshooting

### Common Issues

1. **CORS Errors**
   - Ensure CORS middleware is properly configured
   - Check if frontend URL is allowed

2. **MongoDB Connection**
   - Verify MongoDB is running
   - Check connection string in `main.py`

3. **OTP Not Sending**
   - Ensure pywhatkit is properly configured
   - Check WhatsApp Web is accessible
   - Verify phone number format

4. **Token Expiration**
   - Tokens expire after 30 minutes
   - Implement refresh token mechanism for production

### Debug Mode
- Backend: Set `reload=True` in uvicorn for auto-reload
- Frontend: Use `flutter run --debug` for detailed logs

## 📈 Next Steps

### Enhancements
1. **Real-time notifications** using WebSockets
2. **File upload** for medical documents
3. **Payment integration** for appointment fees
4. **Push notifications** for appointment reminders
5. **Offline support** with local database sync
6. **Multi-language support**
7. **Admin dashboard** for clinic management

### Performance
1. **Database indexing** for faster queries
2. **Caching** with Redis
3. **Image optimization** for clinic photos
4. **API rate limiting** and throttling

## 📞 Support

For issues or questions:
1. Check the API documentation at `http://localhost:8000/docs`
2. Review the Flutter logs for frontend issues
3. Check MongoDB logs for database issues
4. Verify network connectivity between frontend and backend

---

**Happy Coding! 🎉**
