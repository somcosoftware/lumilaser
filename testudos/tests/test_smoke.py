"""Smoke test: LumiLaser starts and shows its first screen."""

import pytest
from conftest import visible


@pytest.mark.tc_desc(
    'Start LumiLaser. The home screen is shown, with "Procedures" and "Procedures Records" '
    "(the Treatment history), and no Treatment is running."
)
@pytest.mark.tc_req_id("SRS-001")
def test_app_starts_on_home_screen(lumilaser):
    assert visible(lumilaser, "proceduresButton")
    assert visible(lumilaser, "historyButton")
    assert not visible(lumilaser, "procedureView")
