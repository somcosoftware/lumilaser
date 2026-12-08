# LumiLaser UI requirements

The software requirements (SRS) that the Testudos UI tests in [tests/](tests/) verify. Each test names
each requirement it covers with Testudos' built-in marker `@pytest.mark.tc_req_id("SRS-...")`, one
marker per requirement. The test report lists them for every test case.

LumiLaser is a UI demo, not a medical device (see the README). These requirements describe the
demo's user interface only.

Labels in quotes are shown on screen exactly as written, for example "Finish now".

## Terms

- **Treatment**: one run of the laser on the selected body part, from pressing start until it is
  Completed or Stopped.
- **Completed**: the outcome of a Treatment that reached the end of its time, including one
  fast-forwarded with "Finish now".
- **Stopped**: the outcome of a Treatment ended early by the operator with "Stop".

## Requirements

| ID | Requirement |
| --- | --- |
| SRS-001 | The application starts on the home screen, which offers "Procedures" and "Procedures Records" (the Treatment history). |
| SRS-002 | The side menu and the back arrows reach every main view: the Treatment history, the pre-defined protocols, the custom parameters and body-part selection, and lead back to the home screen. |
| SRS-003 | On body-part selection, a click inside any of the eight regions of the 3D model (head, chest, left and right arm, left and right hip, left and right calf) opens muscle selection for that body part. |
| SRS-004 | After a body part, a muscle and the parameters are chosen, "Start procedure" starts a Treatment on the procedure screen, with "Stop" and "Finish now" available while it runs. |
| SRS-005 | "Finish now" runs the remaining time down to zero; the Treatment is Completed, the dial shows "Done!", and the Treatment history shows the Treatment without a "Stopped" mark. |
| SRS-006 | "Stop" ends the Treatment early; it is Stopped, and the Treatment history marks it "Stopped". |
| SRS-007 | The time, power, duty cycle and fluence set with the sliders are the values shown on the procedure screen. |

## Traceability

| ID | Test |
| --- | --- |
| SRS-001 | `test_smoke.py::test_app_starts_on_home_screen` |
| SRS-002 | `test_navigation.py::test_side_menu_opens_history`<br>`test_navigation.py::test_side_menu_opens_procedure_views`<br>`test_navigation.py::test_protocol_leads_to_body_part_selection` |
| SRS-003 | `test_body_parts.py::test_body_part_opens_muscle_selection` (one run per region, 8 runs) |
| SRS-004 | `test_treatment.py::test_finish_now_records_completed_treatment`<br>`test_treatment.py::test_stop_records_stopped_treatment` |
| SRS-005 | `test_treatment.py::test_finish_now_records_completed_treatment` |
| SRS-006 | `test_treatment.py::test_stop_records_stopped_treatment` |
| SRS-007 | `test_parameters.py::test_slider_values_shown_on_treatment_screen` |

## Not covered

The tests do not cover Service mode, the emergency close, zooming and rotating the 3D model, or the
GPIO LED/laser output (Raspberry Pi builds).
