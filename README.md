# 📘 Jamia Muhammadia Saifia (Jaranwala) Attendance App (Teacher-Only)


## 📌 Project Overview

This is a **teacher-only attendance management mobile app** designed for **Jamia / Madarisa / School** use.

The app focuses on:

* **Location-based (Geo-fenced) attendance**
* **Teacher-wise data isolation**
* **Simple but secure workflows**
* **Admin-controlled system**

Only **8–10 teachers** & **01 Admin** will use the app initially, but the system is scalable.

---

## 🎯 Core Objectives

* Prevent fake attendance
* Allow attendance **only inside school location**
* Show teachers **only their own data**
* Centralized admin control
* Simple UX for non-technical users

---

## 🧑‍🏫 User Roles

### 1️⃣ Admin

* Add / remove teachers
* Assign students to teachers
* Configure school geo-location
* View all attendance reports
* Approve / reject leaves

### 2️⃣ Teacher

* Mark own attendance (geo-fenced)
* View working days, leaves, late days
* Manage own students
* Mark student attendance
* Apply for leave

---

## 🧱 Tech Stack

### Frontend

* **Flutter (Stable)**
* **GetX** (State Management, Navigation, Dependency Injection)

### Backend

* **Firebase Authentication** (Email / Password)
* **Cloud Firestore** (Database)
* **Cloud Functions** (Business logic, validations)
* **Firebase Cloud Messaging** (Notifications)

### Location

* `geolocator`
* Custom distance calculation (Haversine formula)

---

## 📂 Project Structure

```
lib/
 ├── core/
 │   ├── constants/
 │   ├── services/        // auth, firestore, location
 │   ├── utils/
 │   └── widgets/
 │
 ├── features/
 │   ├── auth/
 │   ├── attendance/
 │   ├── students/
 │   ├── leaves/
 │   ├── dashboard/
 │   └── admin/
 │
 ├── routes/
 ├── bindings/
 └── main.dart
```

---

## 🗺️ Geo-Fencing Logic

* School location is stored in Firestore
* Teacher must be **inside defined radius (e.g. 150m)**
* Attendance button is disabled outside the region
* Attendance can be marked **only once per day**

---

## 🕘 Attendance Rules

### Teacher Attendance

* Present
* Late (after defined time)
* Leave
* Absent (auto-calculated)

### Student Attendance

* Present
* Leave
* Absent

---

## 🗃️ Firestore Collections

### users

* uid
* name
* role (admin / teacher)
* assignedClasses

### geo_config

* latitude
* longitude
* radius

### students

* name
* classId
* teacherId

### attendance

* teacherId
* date
* status
* checkInTime
* lat / lng

### student_attendance

* studentId
* teacherId
* date
* status
* reason

### leaves

* userId
* from
* to
* reason
* status

---

## 🔐 Security Rules (Concept)

* Teachers can:

  * Read/write **only their own attendance**
  * Read **only their students**
* Admin can read/write everything
* Attendance creation validated via Cloud Functions

---

## 📊 Reports

* Daily attendance
* Monthly teacher summary
* Student attendance report
* Export (future): PDF / Excel

---

## 🔔 Notifications

* Attendance available when inside geo-fence
* Leave approval / rejection
* Important announcements

---

## 🚀 Development Phases

### Phase 1 – Foundation

* Flutter setup
* Firebase integration
* Authentication
* Role handling

### Phase 2 – Core Features

* Geo-fenced attendance
* Teacher dashboard
* Student assignment

### Phase 3 – Management

* Leave system
* Reports
* Notifications

### Phase 4 – Polish & Security

* Offline sync
* Logs & audit
* Performance optimization

---

## 🧠 Notes for Future Reference

* Avoid FlutterFlow due to logic limitations
* Prefer Cloud Functions for validations
* Keep attendance immutable after submission
* Optimize Firestore indexes early

---

## ✅ Status

🟡 Under active development

## fonts
Heading : Sora [Weight: 600, Size: 19]
Body : Manrope [Weight: 500, Size: 12]

---

**Author:** Hafiz Muhammad Abu Bakar


ADMIN
 └── TEACHER
      ├── TeacherAttendance
      ├── LeaveRequests
      ├── Lectures
      └── STUDENT
           ├── StudentAttendance
           ├── Fees
           └── Records

/users
/teachers
/students
/attendance
/lectures
/leave_requests
/clock_logs
        
/teachers/{teacherId}
├── profile (doc fields)
├── students
│    └── {studentId}
│         ├── attendance
│         ├── fees
│         └── records
├── teacher_attendance / clock_logs
├── lectures
├── leave_requests

