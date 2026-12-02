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

db.files.insertMany([
    {
        filename: "asset_finder.gd", 
        status: "complete", 
        lastModified: new Date("12/1/2026")
    },
    {
        filename: "asset_import.gd", 
        status: "complete", 
        lastModified: new Date("12/1/2026")
    }
]);

db.main.find();
db.files.find();
