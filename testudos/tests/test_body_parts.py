"""Body-part selection: each of the eight regions on the 3D model opens its muscles.

The click point is computed from the app's own region polygons (in the local
coordinates of the body-part MouseArea), so it does not depend on the window size.
"""

import pytest
from conftest import (
    BODY_PART_PROMPTS,
    find_in,
    open_body_part_selection,
    select_body_part,
    visible,
)


@pytest.fixture(params=list(BODY_PART_PROMPTS))
def region(request):
    """One run per body-part region (a fixture, not @pytest.mark.parametrize, so the
    report does not list all eight regions as a marker on every run)."""
    return request.param


@pytest.mark.tc_desc(
    "Open a pre-defined protocol and click inside one body-part region of the 3D model "
    "(the test name shows which). Muscle selection opens for that body part: the prompt "
    'reads "Select <body part> muscle", its muscles are listed and the body-part areas '
    "are hidden."
)
@pytest.mark.tc_req_id("SRS-003")
def test_body_part_opens_muscle_selection(lumilaser, region):
    open_body_part_selection(lumilaser)

    view = select_body_part(lumilaser, region)

    prompt = lumilaser.get_object("musclePrompt")
    assert prompt.text == f"Select {BODY_PART_PROMPTS[region]} muscle"
    assert find_in(lumilaser, view, "muscleButton0") is not None
    assert not visible(lumilaser, "bodyPartArea")
