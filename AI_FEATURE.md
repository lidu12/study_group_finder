# AI feature — Study Planner

The AI Study Planner generates a timed agenda from a study topic,
a learning goal, and the time the student has available.

## Consent and disclosure

Before sending the request, the app tells the student which inputs
will be sent to the project's FastAPI server and Google Gemini.
The student can cancel or confirm. The app sends the request only
after confirmation.

The app asks students to leave out personal information and
reminds them to check the AI-generated plan for mistakes.

## How it works

Flutter calls `POST /study-plans` through `PlannerRepository`.
FastAPI calls Gemini and validates the returned plan. The Gemini
API key is configured on the backend through `GEMINI_API_KEY`.
The model used for the live check was `gemini-3.5-flash-lite`.

If generation fails or takes too long, the app shows an error
and lets the student try again.

## Verification

- A real Gemini agenda appeared in Flutter during a local Chrome check.
- Flutter repository tests cover a successful response, a timeout,
  and malformed data.
- The analyzer found no issues. All 32 Flutter tests passed on the
  AI planner branch.
  - Canceling the consent dialog sent no request to the planner endpoint.