/* global use, db */
// MongoDB Playground
// Use Ctrl+Space inside a snippet or a string literal to trigger completions.

// The current database to use.
use("pluginDB");

// Main file
db.main.insertOne({
        filename: "plugin.gd", 
        status: "functional", 
        lastModified: new Date("12/1/2026")
    });
// MultiSpriteZ Folder
db.files.insertMany([
    {
        filename: "asset_finder.gd", 
        status: "complete", 
        lastModified: new Date("12/8/2026")
    },
    {
        filename: "asset_import.gd", 
        status: "complete", 
        lastModified: new Date("12/1/2026")
    },
    {
        filename: "layer_label.gd",
        status: "complete",
        lastModified: new Date("12/6/2026")
    },
    {
        filename: "layer_row.gd",
        status: "complete",
        lastModified: new Date("12/3/2026")
    },
    {
        filename: "layer_sort.gd",
        status: "complete",
        lastModified: new Date("12/8/2026")
    },
    {
        filename: "sprite_rotate.gd",
        status: "complete",
        lastModified: new Date("12/3/2026")
    },
    {
        filename: "sprie_flip.gd",
        status: "complete",
        lastModified: new Date("12/8/2026")
    },
]);

// UI Folder
db.files.insertMany([
    {
        filename: "UI",
        status: "functional",
        lastModified: new Date("12/8/2026")
    },
    {
        filename: "Multi_SpriteZ_UI.gd",
        status: "pending updates",
        lastModified: new Date("12/8/2026")
    },
    {
        filename: "layer_row.gd",
        status: "pending updates",
        lastModified: new Date("12/6/2026")
    },
    {
        filename: "row_button.gd",
        status: "complete",
        lastModified: new Date("12/8/2026")
    },
    // Test Scenes
    {
        filename: "Multi_Sprite_Z.tscn",
        status: "pending updates",
        lastModified: new Date("12/8/2026")
    },
    {
        filename: "layer_row.tscn",
        status: "pending updates",
        lastModified: new Date("12/6/2026")
    }
]);

db.main.find();
db.files.find();
