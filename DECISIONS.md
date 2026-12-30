# Project decisions

## 1. Save student profiles in Firestore and study activity on the device

We use Firebase Authentication to identify each student and Cloud Firestore
to save their profile, selected courses, and availability. We save study
sessions, group activity, and RSVPs on the device so students can reopen
the app and find their activity again on the same device.

## 2. Call Gemini through FastAPI

The app asks for consent before sending the study topic, goal, and available
time to FastAPI. FastAPI calls Gemini to generate the agenda. This keeps the
Gemini API key on the server and gives students a choice before they share
their planner input.

## 3. Make device location optional for study sessions

Students can attach their Android phone's location or type a meeting place.
We kept the manual option so students can still publish a session if they
decline location permission, turn off location services, or the request
takes too long.