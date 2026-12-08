"""Navigation: the side menu and the back arrows reach every main view."""

import pytest
from conftest import go_home, visible, wait_for_screen, SCREEN_TIMEOUT


@pytest.mark.tc_desc(
    'On the home screen, press "Procedures Records". The Treatment history opens and shows '
    '"No medical records". The back arrow returns to the home screen.'
)
@pytest.mark.tc_req_id("SRS-002")
def test_side_menu_opens_history(lumilaser):
    lumilaser.click_button("historyButton")
    wait_for_screen(lumilaser, "historyView")
    lumilaser.wait_for_object_by_text("No medical records", timeout=SCREEN_TIMEOUT)

    lumilaser.mouse_click("backButtonMouseArea")
    lumilaser.wait_for_object("historyButton", timeout=SCREEN_TIMEOUT)


@pytest.mark.tc_desc(
    'Press "Procedures", then "Pre-defined protocols": the protocol list opens and the '
    'button is highlighted. Press "Custom procedure": the parameters screen opens and '
    "that button is highlighted. The side-menu back arrow returns to the home screen."
)
@pytest.mark.tc_req_id("SRS-002")
def test_side_menu_opens_procedure_views(lumilaser):
    lumilaser.click_button("proceduresButton")
    lumilaser.wait_for_object("predefinedProtocolsButton", timeout=SCREEN_TIMEOUT)

    lumilaser.click_button("predefinedProtocolsButton")
    wait_for_screen(lumilaser, "protocolsView")
    assert lumilaser.get_object("predefinedProtocolsButton").isSelected

    lumilaser.click_button("customProcedureButton")
    wait_for_screen(lumilaser, "parametersView")
    assert lumilaser.get_object("customProcedureButton").isSelected
    assert not visible(lumilaser, "protocolsView")

    lumilaser.mouse_click("sideMenuBackButton")
    lumilaser.wait_for_object("historyButton", timeout=SCREEN_TIMEOUT)
    assert not visible(lumilaser, "parametersView")


@pytest.mark.tc_desc(
    "Open the first pre-defined protocol. Body-part selection opens with the clickable "
    "body-part areas. The back arrow returns to the home screen and hides the areas."
)
@pytest.mark.tc_req_id("SRS-002")
def test_protocol_leads_to_body_part_selection(lumilaser):
    lumilaser.click_button("proceduresButton")
    lumilaser.click_button(
        lumilaser.wait_for_object("predefinedProtocolsButton", timeout=SCREEN_TIMEOUT)
    )
    wait_for_screen(lumilaser, "protocolsView")
    lumilaser.mouse_click(
        lumilaser.wait_for_object("protocolButton0MouseArea", timeout=SCREEN_TIMEOUT)
    )
    wait_for_screen(lumilaser, "bodyPartSelectorView")
    assert visible(lumilaser, "bodyPartArea")

    go_home(lumilaser)
    assert not visible(lumilaser, "bodyPartArea")
