from typing import Annotated

from fastapi import FastAPI, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel


class GroupResponse(BaseModel):
    id: str
    name: str
    courseCode: str
    courseName: str
    description: str
    creatorName: str
    memberCount: int


app = FastAPI(title="Study Group Finder API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"],
    allow_methods=["GET"],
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