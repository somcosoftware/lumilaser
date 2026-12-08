"""Parameter sliders: the values set before a Treatment are shown on the Treatment screen."""

import pytest
from conftest import find_in, open_parameters_for, press, wait_for_screen, SCREEN_TIMEOUT

# objectName of the slider -> (value to set, text expected on the Treatment screen)
SLIDER_VALUES = {
    "timeSlider": (75, "1:15"),
    "powerSlider": (2.5, "2.5 W / cm^2"),
    "dutyCycleSlider": (40, "40%"),
    "fluenceSlider": (12, "12 J / cm^2"),
}

# objectName of the slider -> objectName of its row on the Treatment screen
VALUE_ROWS = {
    "timeSlider": "timeValue",
    "powerSlider": "powerValue",
    "dutyCycleSlider": "dutyCycleValue",
    "fluenceSlider": "fluenceValue",
}


@pytest.mark.tc_desc(
    "Open the parameters for the chest and set the sliders to time 1:15, power 2.5 W/cm^2, "
    'duty cycle 40 % and fluence 12 J/cm^2. Press "Start procedure": the procedure screen '
    'shows exactly these four values. The Treatment is then stopped with "Stop".'
)
@pytest.mark.tc_req_id("SRS-007")
def test_slider_values_shown_on_treatment_screen(lumilaser):
    open_parameters_for(lumilaser, "chest")

    for name, (value, _) in SLIDER_VALUES.items():
        slider = lumilaser.wait_for_object(name, timeout=SCREEN_TIMEOUT)
        if name == "timeSlider":
            assert slider.to >= value, "the protocol's maximum time is too short"
        slider.value = value
        assert slider.value == pytest.approx(value)

    press(lumilaser, "startButton")
    tile = wait_for_screen(lumilaser, "procedureParameters")

    for name, (_, text) in SLIDER_VALUES.items():
        row = find_in(lumilaser, tile, VALUE_ROWS[name])
        assert row.value == text, f"{name}: shown {row.value!r}, expected {text!r}"

    press(lumilaser, "stopButton")
    lumilaser.wait_for_object("resetButton", timeout=SCREEN_TIMEOUT)
