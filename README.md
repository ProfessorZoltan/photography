# Photography

A basic static website for black and white photography. Each collection has its own tab.

## Files

| File | Purpose |
| --- | --- |
| `index.html` | The page |
| `style.css` | Layout and typography |
| `script.js` | Builds the tabs and shows the photos |
| `collections.js` | List of collections and the photo order for each |
| `photos/collection-01/` | Photo files for Collection 01 |
| `tools/import-collection.ps1` | Copies photos from a Windows folder and writes their order into `collections.js` |

## Add the photos for Collection 01

From the repository folder on Windows, run:

```
powershell -ExecutionPolicy Bypass -File tools\import-collection.ps1 -Source "D:\photos\2026 Dec edits\Series for web" -Collection 01
```

The script orders photos by file name. Numbers in names are compared as numbers, so `2.jpg` comes before `10.jpg`. To change the order, reorder the file names in the `photos` list in `collections.js`.

## Add a collection

1. Add an entry to `COLLECTIONS` in `collections.js`, for example `{ id: "02", title: "Collection 02", folder: "photos/collection-02", photos: [] }`.
2. Run the import script with `-Collection 02` and the new source folder.

Tabs appear in the order of the entries in `collections.js`.

## View the site

Open `index.html` in a browser. No server or build step is needed.

Large exports slow page loading. A long edge of about 2400 pixels and JPEG quality of about 85 is enough for screen viewing.
