"""Treatment outcomes: a Completed and a Stopped Treatment are both kept in the History."""

import pytest
from testudos import wait_for
from conftest import find_in, history_records, open_history, press, start_treatment, SCREEN_TIMEOUT


def leave_ended_treatment(app):
    """After a Treatment has ended, "Reset" goes back to the parameters screen."""
    press(app, "resetButton")
    app.wait_for_object("parametersView", timeout=SCREEN_TIMEOUT)


@pytest.mark.tc_desc(
    'Start a Treatment on the chest and press "Finish now". The dial runs to the end and '
    'shows "Done!". After "Reset", the Treatment history shows one Completed Treatment: '
    'the protocol name, without a "Stopped" mark.'
)
@pytest.mark.tc_req_id("SRS-004")
@pytest.mark.tc_req_id("SRS-005")
def test_finish_now_records_completed_treatment(lumilaser):
    start_treatment(lumilaser, "chest")

    press(lumilaser, "finishButton")
    dial = lumilaser.get_object("procedureDial")
    wait_for(lambda: dial.isFinished, timeout=SCREEN_TIMEOUT)
    lumilaser.wait_for_object_by_text("Done!", timeout=SCREEN_TIMEOUT)
    lumilaser.wait_for_object("resetButton", timeout=SCREEN_TIMEOUT)

    leave_ended_treatment(lumilaser)
    open_history(lumilaser)

    records = history_records(lumilaser)
    assert len(records) == 1
    record = records[0]
    assert record.stopped is False
    header = find_in(lumilaser, record, "recordHeader")
    assert header.status == ""
    assert record.operationName != ""
    assert header.title == record.operationName


@pytest.mark.tc_desc(
    'Start a Treatment on the chest and press "Stop". The dial shows "Stopped" and does '
    'not reach the end. After "Reset", the Treatment history shows one Treatment marked '
    '"Stopped".'
)
@pytest.mark.tc_req_id("SRS-004")
@pytest.mark.tc_req_id("SRS-006")
def test_stop_records_stopped_treatment(lumilaser):
    start_treatment(lumilaser, "chest")

    press(lumilaser, "stopButton")
    lumilaser.wait_for_object("resetButton", timeout=SCREEN_TIMEOUT)
    lumilaser.wait_for_object_by_text("Stopped", timeout=SCREEN_TIMEOUT)
    assert lumilaser.get_object("procedureDial").isFinished is False

    leave_ended_treatment(lumilaser)
    open_history(lumilaser)

    records = history_records(lumilaser)
    assert len(records) == 1
    record = records[0]
    assert record.stopped is True
    header = find_in(lumilaser, record, "recordHeader")
    assert header.status == "Stopped"
