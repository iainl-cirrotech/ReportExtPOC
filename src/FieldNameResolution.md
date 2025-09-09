// Field Name Resolution Guide for WMS Sales Shipment per LP Report
// 
// This file contains notes on field names that may need adjustment based on your 
// specific Insight Works installation and version. Use the AL Symbol Browser or 
// Object Inspector to verify field names in your environment.
//
// CRITICAL FIELDS TO VERIFY:
//
// 1. DSHIP Package Line Buffer (Table 23044602)
//    - Field to link to Warehouse Shipment: Check for "Order No.", "Source Document No.", "Document No.", or similar
//    - License Plate field: Usually "License Plate No." or "LP No."
//    - Item linking field: Usually "Item No."
//
// 2. IWX LP Header (Table 23044330)
//    - Primary Key: Usually "License Plate No." or "No."
//    - Dimensional fields: Check for "Length", "Width", "Height" or variations like "Dimension 1/2/3"
//    - Weight fields: Check for "Weight", "Gross Weight", "Net Weight"
//    - Weight UoM field: Check for "Weight Unit of Measure", "Weight UoM Code", etc.
//
// 3. IWX LP Line (Table 23044331)
//    - License Plate link: Usually "License Plate No."
//    - Item link: Check for "Item No."
//    - Quantity in PCS: Check for "Quantity", "Quantity (Base)", "PCS Quantity", etc.
//
// 4. Warehouse Shipment Header (Table 7320)
//    - Customer fields: May be "Sell-to Customer No." in some versions, or could be 
//      "Bill-to Customer No.", "Ship-to Code", etc.
//    - Date field: Check for "Shipment Date", "Posting Date", "Creation Date"
//
// COMMON FIELD NAME VARIATIONS BY VERSION:
//
// Insight Works Dynamic Ship:
// - Package Line Buffer may use "Document No." instead of "Order No."
// - Some versions use "LP Code" instead of "License Plate No."
//
// Insight Works License Plate Management:
// - LP Header dimensions may be in separate table or extension
// - Weight might be in "Weight (kg)" or similar format
// - Some versions store dimensions as text fields
//
// TO UPDATE THE REPORT:
// 1. Open the BuildBuffer procedure in 50904.WmsSalesShipmentPerLP.al
// 2. Replace placeholder field names with actual field names from your environment
// 3. Test with a small dataset first
// 4. Verify calculations are correct
//
// TESTING CHECKLIST:
// □ DSHIP Package Line Buffer returns data for warehouse shipments
// □ IWX LP Header provides dimensional data
// □ IWX LP Line provides accurate PCS quantities
// □ Case quantity calculations are correct
// □ Pallet counter displays "X of Y" format
// □ Customer item references resolve correctly
// □ Word layout displays all fields properly
