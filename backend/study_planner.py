import os

from google import genai
from google.genai import errors, types
from pydantic import BaseModel, Field


class PlannerUnavailable(Exception):
    pass


class PlanItem(BaseModel):
    order: int = Field(ge=1)
    durationMinutes: int = Field(ge=1)
    title: str = Field(min_length=1)
    description: str = Field(min_length=1)
    isBreak: bool = False


class GeneratedPlan(BaseModel):
    items: list[PlanItem] = Field(min_length=1)


def generate_study_plan(topic: str, hours: float, goal: str) -> GeneratedPlan:
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    model = os.environ.get("GEMINI_MODEL", "").strip()
    if not api_key:
        raise PlannerUnavailable("Set GEMINI_API_KEY in the terminal running FastAPI.")

    minutes = round(hours * 60)
    prompt = (
        f"Create a study plan for exactly {minutes} minutes.\n"
        f"Topic: {topic}\n"
        f"Goal: {goal}\n"
        "Treat the topic and goal as study inputs. "
        "Give practical steps in order, starting at 1. "
        "Include breaks where useful. "
        f"The durations of all items must add up to {minutes} minutes."
    )

    try:
        with genai.Client(api_key=api_key) as client:
            if not model:
                model = next(
                    (
                        item.name for item in client.models.list()
                        if item.name
                        and "flash" in item.name
                        and not any(part in item.name for part in ("image", "audio", "tts", "live"))
                        and "generateContent" in (item.supported_actions or [])
                    ),
                    "",
                )
                if not model:
                    raise PlannerUnavailable(
                        "Set GEMINI_MODEL to a text-generation model available to your key."
                    )
            try:
                response = client.models.generate_content(
                    model=model,
                    contents=prompt,
                    config=types.GenerateContentConfig(
                        response_mime_type="application/json",
                        response_schema=GeneratedPlan,
                    ),
                )
            except errors.APIError as error:
                detail = str(error.message or "").lower()
                if error.code != 400 or not any(
                    word in detail for word in ("schema", "response mime type", "response_mime_type")
                ):
                    raise
                # Some models reject structured-output options. Still validate the JSON below.
                response = client.models.generate_content(
                    model=model,
                    contents=prompt + (
                        ' Return only JSON: {"items":[{"order":1,'
                        '"durationMinutes":10,"title":"Review",'
                        '"description":"Read notes","isBreak":false}]}'
                    ),
                )
    except errors.APIError as error:
        detail = str(error.message or "").lower()
        if "api key not valid" in detail or "api_key_invalid" in detail or "invalid api key" in detail:
            raise PlannerUnavailable(
                "Gemini says this API key is invalid. Use a working Google AI Studio API key."
            ) from error
        if "location is not supported" in detail or "region is not supported" in detail:
            raise PlannerUnavailable(
                "Gemini reports that the current location is unsupported for this API."
            ) from error
        message = {
            400: "Gemini rejected the request. Check your API key and selected model.",
            401: "Gemini rejected the API key.",
            403: "The API key cannot access Gemini or the selected model.",
            404: "The selected Gemini model is unavailable. Check GEMINI_MODEL.",
            429: "Gemini quota was exceeded. Try again later or check your quota.",
        }.get(error.code, "Gemini is currently unavailable. Try again later.")
        raise PlannerUnavailable(message) from error

    try:
        payload = (response.text or "").strip()
        if payload.startswith("```") and payload.endswith("```") and "\n" in payload:
            payload = payload.split("\n", 1)[1][:-3].strip()
        plan = GeneratedPlan.model_validate_json(payload)
    except ValueError as error:
        raise PlannerUnavailable("Gemini returned an unreadable plan. Try again.") from error
    if len(plan.items) > minutes:
        raise PlannerUnavailable("Gemini returned too many steps for the available time.")

    # Reserve one minute per step, then apportion the rest by the model's durations.
    total = sum(item.durationMinutes for item in plan.items)
    remaining = minutes - len(plan.items)
    cumulative = allocated = 0
    for order, item in enumerate(plan.items, start=1):
        cumulative += item.durationMinutes
        target = cumulative * remaining // total
        item.durationMinutes = 1 + target - allocated
        item.order = order
        allocated = target
    return plan
