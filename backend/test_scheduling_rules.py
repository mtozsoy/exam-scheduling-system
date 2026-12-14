"""Planlama kurallarının testleri.

Veritabanına yalnızca flush yapılır ve her testin sonunda rollback çalışır;
bu yüzden testler veritabanında kalıcı kayıt bırakmaz.
"""
from collections.abc import Iterator
from datetime import date, datetime, time, timedelta

import pytest
from sqlalchemy.orm import Session

from app.db.database import SessionLocal
from app.models.academic_calendar import AcademicCalendar
from app.models.course import Course
from app.models.invigilator import Invigilator
from app.models.room import Room
from app.models.student import Student
from app.models.student_course import StudentCourse
from app.services.scheduling_service import SchedulingService

EXAM_TYPE = "KuralTesti"
COURSE = "KURAL101"
EMPTY_COURSE = "KURAL102"
ROOM = "KURALODA"
SUNDAY = 6


def next_weekday(weekday: int) -> date:
    """Yarından başlayarak istenen haftanın gününü bulur (0=Pazartesi, 6=Pazar)."""
    day = date.today() + timedelta(days=1)
    while day.weekday() != weekday:
        day += timedelta(days=1)
    return day


@pytest.fixture
def db() -> Iterator[Session]:
    session = SessionLocal()
    try:
        session.add_all([
            Course(course_code=COURSE, course_name="Kural Testi", term=1, semester=1),
            Course(course_code=EMPTY_COURSE, course_name="Öğrencisiz", term=1, semester=1),
            Student(student_number=999000001, first_name="Kural", last_name="Testi"),
            Room(room_code=ROOM, building="T", floor=1, capacity=10),
            Invigilator(first_name="Kural", last_name="Gözetmeni"),
            AcademicCalendar(
                academic_year="Test",
                semester="Güz",
                exam_type=EXAM_TYPE,
                start_date=date.today() - timedelta(days=30),
                end_date=date.today() + timedelta(days=30),
                is_active=True,
            ),
        ])
        session.flush()
        session.add(StudentCourse(student_number=999000001, course_code=COURSE))
        session.flush()
        yield session
    finally:
        session.rollback()
        session.close()


def propose(db: Session, start: date, end: date, course: str = COURSE) -> dict:
    return SchedulingService.generate_scheduling_proposals(
        db=db,
        course_code=course,
        duration_minutes=60,
        start_date=start,
        end_date=end,
        daily_start_time=time(9, 0),
        daily_end_time=time(17, 0),
        available_rooms=[db.get(Room, ROOM)],
    )


def validate(db: Session, day: date, course: str = COURSE) -> dict:
    return SchedulingService.validate_exam_schedule(
        db=db,
        course_code=course,
        exam_type=EXAM_TYPE,
        exam_date=day,
        start_time=time(9, 0),
        duration_minutes=60,
        rooms_with_invigilators=[{"room_code": ROOM, "invigilator_id": None}],
    )


def test_valid_schedule_is_accepted(db: Session) -> None:
    assert validate(db, next_weekday(0))["valid"] is True


def test_proposals_are_refused_for_course_without_students(db: Session) -> None:
    monday = next_weekday(0)
    result = propose(db, monday, monday, course=EMPTY_COURSE)
    assert result["success"] is False
    assert "öğrenci bulunmuyor" in result["message"]


def test_validation_refuses_course_without_students(db: Session) -> None:
    result = validate(db, next_weekday(0), course=EMPTY_COURSE)
    assert result["valid"] is False
    assert "öğrenci bulunmuyor" in result["message"]


def test_proposals_never_start_in_the_past(db: Session) -> None:
    now = datetime.now()
    result = propose(db, now.date() - timedelta(days=7), now.date() + timedelta(days=7))
    starts = [
        datetime.fromisoformat(f"{p['date']}T{p['start_time']}") for p in result["proposals"]
    ]
    assert starts
    assert min(starts) > now


def test_proposals_explain_that_calendar_has_expired(db: Session) -> None:
    today = date.today()
    result = propose(db, today - timedelta(days=10), today - timedelta(days=1))
    assert result["success"] is False
    assert "süresi dolmuş" in result["message"]


def test_validation_refuses_past_date(db: Session) -> None:
    last_monday = next_weekday(0) - timedelta(days=14)
    result = validate(db, last_monday)
    assert result["valid"] is False
    assert "geçmiş" in result["message"]


def test_proposals_skip_sundays(db: Session) -> None:
    sunday = next_weekday(SUNDAY)
    result = propose(db, sunday, sunday + timedelta(days=1))
    assert {p["date"] for p in result["proposals"]} == {
        (sunday + timedelta(days=1)).isoformat()
    }


def test_validation_refuses_sunday(db: Session) -> None:
    result = validate(db, next_weekday(SUNDAY))
    assert result["valid"] is False
    assert "Pazar" in result["message"]


def test_proposals_include_invigilator_name(db: Session) -> None:
    monday = next_weekday(0)
    assigned = propose(db, monday, monday)["proposals"][0]["rooms"][0]
    invigilator = db.get(Invigilator, assigned["invigilator_id"])
    assert assigned["invigilator_name"] == f"{invigilator.first_name} {invigilator.last_name}"
