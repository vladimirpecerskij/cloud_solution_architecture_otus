import json
import unittest
from hw_15_cicd.app.main import calculate_health_status, handler


class TestCloudApp(unittest.TestCase):
    def test_healthy_metrics(self):
        res = calculate_health_status(30.0, 45.0)
        self.assertEqual(res["status"], "HEALTHY")

    def test_degraded_metrics(self):
        res = calculate_health_status(92.0, 50.0)
        self.assertEqual(res["status"], "DEGRADED")

    def test_invalid_metrics(self):
        with self.assertRaises(ValueError):
            calculate_health_status(-5.0, 110.0)

    def test_serverless_handler(self):
        resp = handler({}, None)
        self.assertEqual(resp["statusCode"], 200)
        payload = json.loads(resp["body"])
        self.assertEqual(payload["service"], "otus-cloud-app")


if __name__ == "__main__":
    unittest.main()
