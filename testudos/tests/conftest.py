"""Shared fixtures and helpers for the LumiLaser UI tests.

The Testudos engine starts the installed LumiLaser build (profile "LumiLaser" in
../testudos-project.json, windowed with -w) for every test and stops it afterwards.
The treatment history is kept in memory only, so every test starts with an empty
history on the home screen.

Every click goes to a named item in item-local coordinates, never to a fixed window
position, so the tests work the same in a window and in fullscreen.
"""

import pytest
from testudos import is_effectively_visible, wait_for

APP_ID = "LumiLaser"

# Seconds to wait for a screen change. The 3D model makes the first frames slow.
SCREEN_TIMEOUT = 10

# The eight body-part regions of BodyPartAreas.qml (polygonName) and the word the
# muscle selection screen uses for each of them ("Select <word> muscle").
BODY_PART_PROMPTS = {
    "head": "Head",
    "chest": "Chest",
    "leftArm": "Arm",
    "rightArm": "Arm",
    "leftHip": "Hip",
    "rightHip": "Hip",
    "leftCalf": "Calf",
    "rightCalf": "Calf",
}


@pytest.fixture(scope="module")
def testudos_app_id():
    return APP_ID


@pytest.fixture
def lumilaser(testudos_app):
    """A fresh LumiLaser showing the home screen."""
    testudos_app.wait_for_object("proceduresButton", timeout=SCREEN_TIMEOUT)
    return testudos_app


# --- Queries -----------------------------------------------------------------


def visible(app, name):
    """True when the object exists and is visible on screen (with all its parents)."""
    obj = app.get_object(name)
    return obj is not None and is_effectively_visible(obj)


def find_in(app, parent, name, visible_only=True):
    """The first object named `name` (objectName) inside `parent`, or None.

    Walks the tree below `parent` and matches the objectName only (many named items
    here also have a QML id).
    """
    for child in app.get_children(parent):
        if child.objectName == name and (not visible_only or is_effectively_visible(child)):
            return child
        found = find_in(app, child, name, visible_only)
        if found is not None:
            return found
    return None


def wait_for_in(app, parent, name):
    """Wait until a visible object named `name` exists inside `parent` and return it."""
    wait_for(lambda: find_in(app, parent, name) is not None, timeout=SCREEN_TIMEOUT)
    return find_in(app, parent, name)


def wait_for_screen(app, view_name):
    """Wait until the view with this objectName is shown and return it."""
    return app.wait_for_object(view_name, timeout=SCREEN_TIMEOUT)


def history_records(app):
    """The treatment records shown on the History screen, newest first."""
    return [
        child
        for child in app.get_children("historyList")
        if child.objectName == "historyRecord"
    ]


# --- Actions -----------------------------------------------------------------


def press(app, name):
    """Click a WideIconButton (Start, Stop, Finish now, Reset, Adjust parameters).

    These are plain Items with a MouseArea inside; the click has to go to the
    MouseArea itself, whose objectName is "<name>MouseArea".
    """
    app.wait_for_object(name, timeout=SCREEN_TIMEOUT)
    app.mouse_click(name + "MouseArea")


def go_home(app):
    """Go back to the home screen with the top-bar back arrow (not from a Treatment)."""
    for _ in range(5):
        if visible(app, "historyButton"):
            return
        if visible(app, "sideMenuBackButton"):
            app.mouse_click("sideMenuBackButton")
        else:
            app.mouse_click("backButtonMouseArea")
        wait_for(
            lambda: visible(app, "historyButton") or visible(app, "backButtonMouseArea")
            or visible(app, "sideMenuBackButton"),
            timeout=SCREEN_TIMEOUT,
        )
    app.wait_for_object("historyButton", timeout=SCREEN_TIMEOUT)


def open_history(app):
    """From any screen but a running Treatment, open the History screen."""
    go_home(app)
    app.click_button("historyButton")
    return wait_for_screen(app, "historyView")


def open_body_part_selection(app):
    """Home -> Procedures -> Pre-defined protocols -> first protocol."""
    app.click_button("proceduresButton")
    app.wait_for_object("predefinedProtocolsButton", timeout=SCREEN_TIMEOUT)
    app.click_button("predefinedProtocolsButton")
    wait_for_screen(app, "protocolsView")
    app.mouse_click(app.wait_for_object("protocolButton0MouseArea", timeout=SCREEN_TIMEOUT))
    return wait_for_screen(app, "bodyPartSelectorView")


def point_in_polygon(x, y, points):
    """Ray casting, the same rule as BodyPartAreas.pointInPolygon()."""
    inside = False
    j = len(points) - 1
    for i, p in enumerate(points):
        q = points[j]
        if (p["y"] > y) != (q["y"] > y) and x < (q["x"] - p["x"]) * (y - p["y"]) / (
            q["y"] - p["y"]
        ) + p["x"]:
            inside = not inside
        j = i
    return inside


def region_point(app, region):
    """A point inside the named region, in bodyPartArea's local coordinates.

    Reads the app's own `polygons` (BodyPartAreas, the parent of bodyPartArea, which the
    MouseArea fills) and takes the average of the region's vertices.
    """
    area = app.wait_for_object("bodyPartArea", timeout=SCREEN_TIMEOUT)
    polygons = app.get_parent(area).polygons
    points = next(p["points"] for p in polygons if p["polygonName"] == region)
    x = sum(p["x"] for p in points) / len(points)
    y = sum(p["y"] for p in points) / len(points)
    assert point_in_polygon(x, y, points), f"vertex average of {region} is outside it"
    return area, round(x), round(y)


def select_body_part(app, region):
    """On the body-part screen, click inside `region`; wait for muscle selection."""
    area, x, y = region_point(app, region)
    app.mouse_click(area, x, y)
    return wait_for_screen(app, "muscleSelectionView")


def open_parameters_for(app, region="chest"):
    """Home -> pre-defined protocol -> body part -> first muscle -> parameters screen."""
    open_body_part_selection(app)
    select_body_part(app, region)
    view = app.get_object("muscleSelectionView")
    app.click_button(wait_for_in(app, view, "muscleButton0"))
    wait_for(lambda: app.get_object("adjustParametersButton").enabled, timeout=SCREEN_TIMEOUT)
    press(app, "adjustParametersButton")
    return wait_for_screen(app, "parametersView")


def start_treatment(app, region="chest"):
    """Open the parameters for `region` and press "Start procedure"."""
    open_parameters_for(app, region)
    press(app, "startButton")
    wait_for_screen(app, "procedureView")
    app.wait_for_object("stopButton", timeout=SCREEN_TIMEOUT)
