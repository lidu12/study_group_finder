from typing import Annotated

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from backend.study_planner import GeneratedPlan, PlannerUnavailable, generate_study_plan


class GroupResponse(BaseModel):
    id: str
    name: str
    courseCode: str
    courseName: str
    description: str
    creatorName: str
    memberCount: int


class StudyPlanRequest(BaseModel):
    topic: str = Field(min_length=1, max_length=120)
    hours: float = Field(ge=0.25, le=12)
    goal: str = Field(min_length=1, max_length=400)


app = FastAPI(title="Study Group Finder API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"],
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)

GROUPS = (
    GroupResponse(
        id="grp_001",
        name="Flutter & Dart Pioneers",
        courseCode="SEng3112",
        courseName="Mobile Application Development",
        description="Work together on Flutter labs and review Dart concepts.",
        creatorName="Demo Organizer",
        memberCount=4,
    ),
    GroupResponse(
        id="grp_002",
        name="Architecture Patterns Squad",
        courseCode="SEng3121",
        courseName="Software Architecture and Design",
        description="Discuss architecture patterns and compare design choices.",
        creatorName="Demo Organizer",
        memberCount=5,
    ),
    GroupResponse(
        id="grp_003",
        name="OS Kernel Explorers",
        courseCode="CS3101",
        courseName="Operating Systems",
        description="Review process scheduling and memory management.",
        creatorName="Demo Organizer",
        memberCount=3,
    ),
    GroupResponse(
        id="grp_004",
        name="AI & Gemini Research Group",
        courseCode="SEng4131",
        courseName="Artificial Intelligence",
        description="Review AI concepts and discuss practical examples.",
        creatorName="Demo Organizer",
        memberCount=6,
    ),
)


@app.get("/groups", response_model=list[GroupResponse])
def list_groups(
    course_code: Annotated[str | None, Query(min_length=1)] = None,
) -> list[GroupResponse]:
    if course_code is None:
        return list(GROUPS)

    requested_course = course_code.casefold()
    return [
        group
        for group in GROUPS
        if group.courseCode.casefold() == requested_course
    ]


@app.post("/study-plans", response_model=GeneratedPlan)
def create_study_plan(request: StudyPlanRequest) -> GeneratedPlan:
    topic = request.topic.strip()
    goal = request.goal.strip()

    if not topic or not goal:
        raise HTTPException(
            status_code=422,
            detail="Enter a study topic and goal.",
        )

    try:
        return generate_study_plan(topic, request.hours, goal)
    except PlannerUnavailable as error:
        raise HTTPException(status_code=503, detail=str(error)) from error
    except Exception as error:
        raise HTTPException(
            status_code=503,
            detail="Could not generate a study plan. Please try again.",
        ) from error