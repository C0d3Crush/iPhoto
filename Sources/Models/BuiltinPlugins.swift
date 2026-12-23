// Definitionen der Builtin-Panels — von App (PluginStore) und CLI genutzt.
enum BuiltinPlugins {
    static let all: [(filename: String, json: String)] = [
        ("builtin-compare.json", """
        {
          "id": "com.iphoto.builtin.compare",
          "name": "Bildvergleich",
          "icon": "arrow.left.arrow.right",
          "builtin": "compare",
          "order": 0,
          "defaultEnabled": true,
          "storageKey": "feature.compareEnabled"
        }
        """),
        ("builtin-toolbox.json", """
        {
          "id": "com.iphoto.builtin.toolbox",
          "name": "Werkzeuge",
          "icon": "hammer",
          "builtin": "toolbox",
          "order": 1,
          "defaultEnabled": false,
          "storageKey": "plugin.werkzeuge"
        }
        """),
        ("builtin-rating.json", """
        {
          "id": "com.iphoto.builtin.rating",
          "name": "Bewertung",
          "icon": "star.fill",
          "builtin": "rating",
          "order": 1,
          "defaultEnabled": true,
          "storageKey": "plugin.bewertung"
        }
        """),
        ("builtin-metadata.json", """
        {
          "id": "com.iphoto.builtin.metadata",
          "name": "Metadaten",
          "icon": "info.circle",
          "builtin": "metadata",
          "order": 2,
          "defaultEnabled": true,
          "storageKey": "plugin.metadata"
        }
        """),
        ("builtin-adjustments.json", """
        {
          "id": "com.iphoto.builtin.adjustments",
          "name": "Anpassungen",
          "icon": "slider.horizontal.3",
          "builtin": "adjustments",
          "order": 3,
          "defaultEnabled": false,
          "storageKey": "plugin.anpassungen"
        }
        """),
        ("builtin-local.json", """
        {
          "id": "com.iphoto.builtin.local",
          "name": "Lokal",
          "icon": "paintbrush",
          "builtin": "local",
          "order": 4,
          "defaultEnabled": false,
          "storageKey": "plugin.lokal"
        }
        """),
        ("builtin-presets.json", """
        {
          "id": "com.iphoto.builtin.presets",
          "name": "Rezepte",
          "icon": "wand.and.stars",
          "builtin": "presets",
          "order": 5,
          "defaultEnabled": false,
          "storageKey": "plugin.rezepte"
        }
        """),
        ("builtin-analyse.json", """
        {
          "id": "com.iphoto.builtin.analyse",
          "name": "Analyse",
          "icon": "chart.bar.xaxis",
          "builtin": "analyse",
          "order": 6,
          "defaultEnabled": false,
          "storageKey": "plugin.analyse"
        }
        """),
        ("builtin-hotpixel.json", """
        {
          "id": "com.iphoto.builtin.hotpixel",
          "name": "Hotpixel",
          "icon": "dot.radiowaves.right",
          "builtin": "hotpixel",
          "order": 8,
          "defaultEnabled": false,
          "storageKey": "plugin.hotpixel"
        }
        """),
        ("builtin-inpaint.json", """
        {
          "id": "com.iphoto.builtin.inpaint",
          "name": "Inpaint",
          "icon": "wand.and.rays",
          "builtin": "inpaint",
          "order": 9,
          "defaultEnabled": false,
          "storageKey": "plugin.inpaint"
        }
        """),
        ("builtin-similar.json", """
        {
          "id": "com.iphoto.builtin.similar",
          "name": "Ähnliche Bilder",
          "icon": "square.on.square.dashed",
          "builtin": "similar",
          "order": 10,
          "defaultEnabled": true,
          "storageKey": "plugin.similar"
        }
        """),
        ("builtin-people.json", """
        {
          "id": "com.iphoto.builtin.people",
          "name": "Menschen",
          "icon": "person.2",
          "builtin": "people",
          "order": 11,
          "defaultEnabled": true,
          "storageKey": "plugin.people"
        }
        """),
        ("builtin-storage.json", """
        {
          "id": "com.iphoto.builtin.storage",
          "name": "Speicher",
          "icon": "internaldrive",
          "builtin": "storage",
          "order": 12,
          "defaultEnabled": true,
          "storageKey": "plugin.speicher"
        }
        """),
    ]
}
