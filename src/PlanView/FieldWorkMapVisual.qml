import QtQuick
import QtLocation

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlightMap

/// Field Work Complex Mission Item visuals: the field, the path, and while the item is selected the crop rows and
/// the edge the rows are parallel to
TransectStyleMapVisuals {
    polygonInteractive:     true
    showTransectPairArrows: false   // The path is a single transect with many points

    property var _mapViews: []

    // A MapItemView goes in the map with addMapItemView, not addMapItem
    function _addMapView(component) {
        const view = fieldObjMgr.createObject(component, map)
        map.addMapItemView(view)
        _mapViews.push(view)
    }

    Component.onCompleted: {
        fieldObjMgr.createObject(referenceEdgeComponent, map, true /* parentObjectIsMap */)
        _addMapView(cropRowsComponent)
        _addMapView(shortRunInsComponent)
    }
    Component.onDestruction: {
        // The map keeps raw pointers to its views and uses them when it is destroyed: a view destroyed without
        // removing it first crashes the application on exit
        if (map) {
            for (const view of _mapViews) {
                if (view) {
                    map.removeMapItemView(view)
                }
            }
        }
        _mapViews = []
        fieldObjMgr.destroyObjects()
    }

    QGCDynamicObjectManager {
        id: fieldObjMgr
    }

    Component {
        id: cropRowsComponent

        MapItemView {
            model: object.isCurrentItem ? object.cropRows : []

            delegate: MapPolyline {
                z:          QGroundControl.zOrderTrajectoryLines - 1
                path:       modelData
                line.width: 3
                line.color: "#7cb342"
                opacity:    0.8
            }
        }
    }

    // Where the warning of the editor comes from: the rows the rover enters without room to straighten after a turn
    Component {
        id: shortRunInsComponent

        MapItemView {
            z:     QGroundControl.zOrderMapItems + 1   // the view itself: over the fill of the field
            model: object.isCurrentItem ? object.shortRunIns : []

            delegate: MapQuickItem {
                z:              QGroundControl.zOrderMapItems + 1
                coordinate:     modelData
                anchorPoint.x:  sourceItem.width / 2
                anchorPoint.y:  sourceItem.height / 2

                sourceItem: Rectangle {
                    width:          ScreenTools.defaultFontPixelHeight * 1.2
                    height:         width
                    radius:         width / 2
                    color:          "transparent"
                    border.width:   3
                    border.color:   "#ff9800"
                }
            }
        }
    }

    Component {
        id: referenceEdgeComponent

        MapPolyline {
            z:          QGroundControl.zOrderMapItems
            path:       object.referenceEdge
            line.width: 6
            line.color: "#ffd54f"
            visible:    object.isCurrentItem
        }
    }
}
