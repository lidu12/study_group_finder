import unittest

from fastapi.testclient import TestClient

from backend.main import app


class GroupDiscoveryTests(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)
        self.addCleanup(self.client.close)

    def test_returns_all_demo_groups(self):
        response = self.client.get("/groups")

        self.assertEqual(response.status_code, 200)
        groups = response.json()
        self.assertEqual(len(groups), 4)
        self.assertEqual(
            set(groups[0]),
            {
                "id",
                "name",
                "courseCode",
                "courseName",
                "description",
                "creatorName",
                "memberCount",
            },
        )

    def test_filters_by_course_code(self):
        response = self.client.get(
            "/groups", params={"course_code": "SEng3112"}
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            [group["id"] for group in response.json()],
            ["grp_001"],
        )

    def test_returns_an_empty_list_when_no_group_matches(self):
        response = self.client.get("/groups", params={"course_code": "CS3202"})

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), [])

    def test_rejects_a_blank_course_code(self):
        response = self.client.get("/groups", params={"course_code": ""})

        self.assertEqual(response.status_code, 422)