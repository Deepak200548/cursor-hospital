import random
import pywhatkit as kit
from fastapi import FastAPI, HTTPException, Depends, status, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel,Field
from datetime import datetime, timedelta
from jose import jwt, JWTError
from fastapi.security import OAuth2PasswordBearer
from pymongo import MongoClient
from bson import ObjectId

app = FastAPI()

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your frontend URL
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["*"],
)

# Add middleware to handle OPTIONS requests globally
@app.middleware("http")
async def cors_handler(request: Request, call_next):
    if request.method == "OPTIONS":
        response = JSONResponse({"message": "OK"})
        response.headers["Access-Control-Allow-Origin"] = "*"
        response.headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, DELETE, OPTIONS"
        response.headers["Access-Control-Allow-Headers"] = "*"
        response.headers["Access-Control-Allow-Credentials"] = "true"
        return response
    
    response = await call_next(request)
    response.headers["Access-Control-Allow-Origin"] = "*"
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, DELETE, OPTIONS"
    response.headers["Access-Control-Allow-Headers"] = "*"
    response.headers["Access-Control-Allow-Credentials"] = "true"
    return response

SECRET_KEY = "qwaszxerdfcvtyghbnuijkm,opl;./"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

# In-memory OTP store: phone_number -> otp
otp_store = {}

class OTPRequest(BaseModel):
    phone_number: str   # format: +91XXXXXXXXXX

class OTPVerifyRequest(BaseModel):
    phone_number: str
    otp: str

def generate_otp():
    return str(random.randint(1000, 9999))

def create_access_token(data: dict):
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

def verify_token(token: str):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload
    except JWTError:
        return None

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="token")

async def get_current_user(token: str = Depends(oauth2_scheme)):
    payload = verify_token(token)
    if payload is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authentication credentials",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return payload

@app.post("/send-otp/")
def send_otp(request: OTPRequest):
    print(request.phone_number)
    otp = generate_otp()
    otp_store[request.phone_number] = otp
    try:
        kit.sendwhatmsg_instantly(
            phone_no=request.phone_number,
            message=f"Your OTP is {otp}",
            wait_time=15,
            tab_close=True,
            close_time=3
        )
        return {"status": "success", "otp": otp}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/verify-otp/")
def verify_otp(request: OTPVerifyRequest):
    stored_otp = otp_store.get(request.phone_number)
    if stored_otp is None or stored_otp != request.otp:
        raise HTTPException(status_code=401, detail="Invalid OTP")
    access_token = create_access_token({"sub": request.phone_number})
    otp_store.pop(request.phone_number, None)
    return {"access_token": access_token, "token_type": "bearer"}

@app.get("/protected-route")
async def protected_route(current_user: dict = Depends(get_current_user)):
    return {"message": "Welcome!", "user": current_user}

# mongodb database

client=MongoClient("mongodb://localhost:27017")
db=client["hospital"]
patients=db["patients"]
doctors=db["doctors"]
appointments = db["appointments"]

all_patient_ids = [str(doc['_id']) for doc in patients.find({}, {'_id': 1})]
all_doctors_ids = [str(doc['_id']) for doc in doctors.find({},{'_id':1})]
all_appoinment_ids = [str(doc['_id'] for doc in appointments.find({},{'_id':1}))]
#functions to update the collections

def update_doctor(doctor_id, update_fields):
    update_fields["updated_at"] = datetime.utcnow()
    result = doctors.update_one(
        {"_id": ObjectId(doctor_id)},
        {"$set": update_fields}
    )
    return result.modified_count

def update_patient(patient_id, update_fields):
    update_fields["updated_at"] = datetime.utcnow()
    result = patients.update_one(
        {"_id": ObjectId(patient_id)},
        {"$set": update_fields}
    )
    return result.modified_count

def update_appointment(appointment_id, update_fields):
    update_fields["updated_at"] = datetime.utcnow()
    result = appointments.update_one(
        {"_id": ObjectId(appointment_id)},
        {"$set": update_fields}
    )
    return result.modified_count

#to insert one data into the table
patient_doc = {
    "name": "Jane Smith",
    "age": 30,
    "gender": "Female",
    "contact_info": {
        "phone": "+91-9876543211",
        "email": "jane.smith@email.com",
        "address": "456 Elm Street, City, State"
    },
    "medical_history": ["Diabetes", "Hypertension"],
    "current_medications": ["Metformin", "Lisinopril"],
    "blood_group": "B+",
    "emergency_contact": {
        "name": "John Smith",
        "relation": "Brother",
        "phone": "+91-9876543212"
    },
    "insurance_details": {
        "provider": "HealthCare Inc.",
        "policy_number": "HC12345678",
        "validity": "2026-12-31"
    },
    "appointments": [],  # List of ObjectId referencing appointments
    "created_at": datetime.utcnow(),
    "updated_at": datetime.utcnow()
}
doctor_doc = {
    "name": "doctor1",
    "specialization": "Cardiologist",
    "qualifications": ["MBBS", "MD Cardiology"],
    "contact_info": {
        "phone": "+91-9876543210",
        "email": "john.doe@hospital.com"
    },
    "experience_years": 15,
    "patients": all_patient_ids,  # List of patient ObjectIds as per your system
    "schedule": {
        "monday": "9am-5pm",
        "tuesday": "9am-5pm",
        "wednesday": "9am-1pm"
    },
    "address": "123 Medical St, City, State",
    "status": "Active",
    "created_at": datetime.utcnow(),
    "updated_at": datetime.utcnow()
}

def insert_doctor(doctor_doc):
    doctor_doc["created_at"] = datetime.utcnow()
    doctor_doc["updated_at"] = datetime.utcnow()
    result = doctors.insert_one(doctor_doc)
    return result.inserted_id

def insert_patient(patient_doc):
    patient_doc["created_at"] = datetime.utcnow()
    patient_doc["updated_at"] = datetime.utcnow()
    result = patients.insert_one(patient_doc)
    return result.inserted_id

def insert_appointment(appointment_doc):
    appointment_doc["created_at"] = datetime.utcnow()
    appointment_doc["updated_at"] = datetime.utcnow()
    result = appointments.insert_one(appointment_doc)
    return result.inserted_id

def delete_doctor(doctor_id):
    result = doctors.delete_one({"_id": ObjectId(doctor_id)})
    return result.deleted_count

def delete_patient(patient_id):
    result = patients.delete_one({"_id": ObjectId(patient_id)})
    return result.deleted_count

def delete_appointment(appointment_id):
    result = appointments.delete_one({"_id": ObjectId(appointment_id)})
    return result.deleted_count

class AppointmentRequest(BaseModel):
    patient_id: str = Field(...)
    doctor_id: str = Field(...)  # Assuming user selects doctor or system assigns
    appointment_date: datetime = Field(...)

@app.post("/book_appointment/")
async def book_appointment(request: AppointmentRequest,current_user: dict = Depends(get_current_user)):
    slot_start = request.appointment_date
    slot_end = slot_start + timedelta(minutes=15)

    conflict = db.appointments.find_one({
        "doctor_id": request.doctor_id,
        "appointment_date": {"$lt": slot_end},
        "$expr": {"$gte": [ { "$add": ["$appointment_date", 15 * 60 * 1000] }, slot_start ]},
        "status": "Booked"
    })
    if conflict:
        raise HTTPException(status_code=409, detail="Appointment slot not available")
    
    new_appointment = {
        "doctor_id": request.doctor_id,
        "patient_id": request.patient_id,
        "appointment_date": request.appointment_date,
        "status": "Booked",
        "created_at": datetime.utcnow(),
        "updated_at": datetime.utcnow()
    }

    result = db.appointments.insert_one(new_appointment)

    return {"appointment_id": str(result.inserted_id), "message": "Appointment successfully booked"}
from fastapi import Body

class AppointmentApproveRequest(BaseModel):
    appointment_id: str = Field(...)

@app.post("/approve_appointment/")
async def approve_appointment(
    request: AppointmentApproveRequest,
    current_user: dict = Depends(get_current_user)
):
    # Ensure appointment exists
    appointment = appointments.find_one({"_id": ObjectId(request.appointment_id)})
    if appointment is None:
        raise HTTPException(status_code=404, detail="Appointment not found")
    
    # Update appointment status
    result = appointments.update_one(
        {"_id": ObjectId(request.appointment_id)},
        {"$set": {"status": "Approved", "updated_at": datetime.utcnow()}}
    )
    if result.modified_count == 0:
        raise HTTPException(status_code=400, detail="Unable to approve appointment")
    
    return {"message": "Appointment approved successfully"}

# Additional endpoints for frontend integration

@app.get("/clinics/")
async def get_clinics():
    """Get all clinics formatted for frontend display"""
    # This would typically fetch from a clinics collection
    # For now, return mock data that matches the frontend expectations
    clinics = [
        {
            "id": "1",
            "name": "MedCare General Clinic",
            "type": "General Medicine",
            "rating": 4.8,
            "distance": 1.2,
            "address": "123 Health Street, Medical District",
            "is_open": True,
            "next_available": "2:30 PM",
            "specialties": ["General", "Cardiology"],
            "phone": "+1 234-567-8901",
        },
        {
            "id": "2",
            "name": "Dental Care Plus",
            "type": "Dental",
            "rating": 4.6,
            "distance": 2.1,
            "address": "456 Smile Avenue, Downtown",
            "is_open": False,
            "next_available": "Tomorrow 9:00 AM",
            "specialties": ["Dental", "Orthodontics"],
            "phone": "+1 234-567-8902",
        },
        {
            "id": "3",
            "name": "Eye Vision Center",
            "type": "Ophthalmology",
            "rating": 4.9,
            "distance": 0.8,
            "address": "789 Vision Boulevard, Central",
            "is_open": True,
            "next_available": "4:15 PM",
            "specialties": ["Ophthalmology", "Optometry"],
            "phone": "+1 234-567-8903",
        },
        {
            "id": "4",
            "name": "Pediatric Health Hub",
            "type": "Pediatrics",
            "rating": 4.7,
            "distance": 3.5,
            "address": "321 Kids Lane, Family District",
            "is_open": True,
            "next_available": "1:45 PM",
            "specialties": ["Pediatrics", "Immunization"],
            "phone": "+1 234-567-8904",
        },
    ]
    return clinics

@app.get("/patients/")
async def get_patients(current_user: dict = Depends(get_current_user)):
    """Get all patients"""
    patient_list = list(patients.find())
    for patient in patient_list:
        patient['_id'] = str(patient['_id'])
    return patient_list

@app.get("/patients/{patient_id}")
async def get_patient(patient_id: str, current_user: dict = Depends(get_current_user)):
    """Get a specific patient"""
    patient = patients.find_one({"_id": ObjectId(patient_id)})
    if patient is None:
        raise HTTPException(status_code=404, detail="Patient not found")
    patient['_id'] = str(patient['_id'])
    return patient

@app.post("/patients/")
async def create_patient(patient_data: dict, current_user: dict = Depends(get_current_user)):
    """Create a new patient"""
    patient_data["created_at"] = datetime.utcnow()
    patient_data["updated_at"] = datetime.utcnow()
    result = patients.insert_one(patient_data)
    return {"id": str(result.inserted_id), "message": "Patient created successfully"}

@app.get("/doctors/")
async def get_doctors(current_user: dict = Depends(get_current_user)):
    """Get all doctors"""
    doctor_list = list(doctors.find())
    for doctor in doctor_list:
        doctor['_id'] = str(doctor['_id'])
    return doctor_list

@app.get("/doctors/{doctor_id}")
async def get_doctor(doctor_id: str, current_user: dict = Depends(get_current_user)):
    """Get a specific doctor"""
    doctor = doctors.find_one({"_id": ObjectId(doctor_id)})
    if doctor is None:
        raise HTTPException(status_code=404, detail="Doctor not found")
    doctor['_id'] = str(doctor['_id'])
    return doctor

@app.post("/doctors/")
async def create_doctor(doctor_data: dict, current_user: dict = Depends(get_current_user)):
    """Create a new doctor"""
    doctor_data["created_at"] = datetime.utcnow()
    doctor_data["updated_at"] = datetime.utcnow()
    result = doctors.insert_one(doctor_data)
    return {"id": str(result.inserted_id), "message": "Doctor created successfully"}

@app.get("/appointments/")
async def get_appointments(current_user: dict = Depends(get_current_user)):
    """Get all appointments"""
    appointment_list = list(appointments.find())
    for appointment in appointment_list:
        appointment['_id'] = str(appointment['_id'])
    return appointment_list

@app.get("/appointments/{appointment_id}")
async def get_appointment(appointment_id: str, current_user: dict = Depends(get_current_user)):
    """Get a specific appointment"""
    appointment = appointments.find_one({"_id": ObjectId(appointment_id)})
    if appointment is None:
        raise HTTPException(status_code=404, detail="Appointment not found")
    appointment['_id'] = str(appointment['_id'])
    return appointment

