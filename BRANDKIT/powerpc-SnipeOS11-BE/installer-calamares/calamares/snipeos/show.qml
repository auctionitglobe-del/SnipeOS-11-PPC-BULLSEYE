/* SnipeOS Calamares slideshow — assembled by assemble-calamares-slides.mjs */
import QtQuick 2.5
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Timer {
        interval: 8000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    function onActivate() { presentation.currentSlide = 0 }
    function onLeave() { }

    Slide {
        Image {
            id: bg_01_welcome_jpg
            source: "01-welcome.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_02_snipe_browser_jpg
            source: "02-snipe-browser.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_03_snipeoffice_jpg
            source: "03-snipeoffice.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_04_inkscape_jpg
            source: "04-inkscape.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_05_kdenlive_jpg
            source: "05-kdenlive.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_06_shotcut_jpg
            source: "06-shotcut.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_07_ardour_jpg
            source: "07-ardour.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_08_audacity_jpg
            source: "08-audacity.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_09_trelby_jpg
            source: "09-trelby.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_10_scribus_jpg
            source: "10-scribus.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_11_kodi_jpg
            source: "11-kodi.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }

    Slide {
        Image {
            id: bg_12_steam_jpg
            source: "12-steam.jpg"
            width: parent.width
            height: parent.height
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
        }
    }
}
