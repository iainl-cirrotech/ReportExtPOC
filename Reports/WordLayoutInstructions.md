# WMS Sales Shipment per License Plate - Word Layout Instructions

## Layout Creation Steps

Since I cannot create an actual .docx file in this environment, please follow these steps to create the Word layout:

### 1. Create Basic Word Document
1. Open Microsoft Word
2. Create a new blank document
3. Save as "WmsSalesShipmentPerLP.docx" in the Reports folder

### 2. Header Section
Insert the following header area:

```
WMS Sales Shipment per License Plate

Shipment No.: [ShipmentNo]
Shipment Date: [ShipmentDate]
Customer No.: [SelltoCustomerNo]
Customer Name: [SelltoCustomerName]
```

### 3. Data Table
Create a table with the following columns and content controls:

| Pallet | License Plate | Item | Customer Ref | PCS | Cases | Pallet Cases | L | W | H | Weight | UoM |
|--------|---------------|------|--------------|-----|-------|-------------|---|---|---|--------|-----|
| [PalletCounterText] | [LicensePlateNo] | [ItemNo] | [CustomerItemReference] | [PickedPCS] | [NumberofCases] | [PalletCaseQty] | [ShipmentLength] | [ShipmentWidth] | [ShipmentHeight] | [ShipmentWeight] | [WeightUnitofMeasure] |

### 4. Content Control Names
The content controls should be named exactly as shown in brackets above (without brackets).

### 5. Table Setup
- Make the table repeating by selecting the data row and setting it to repeat
- Format numbers appropriately (decimals for weights/dimensions, whole numbers for cases)
- Set appropriate column widths for A4 printing

### 6. Save and Deploy
1. Save the document as .docx format
2. Place it in the Reports folder of the AL project
3. The report will automatically use this layout

## Alternative: Use VS Code Extension
If you have the AL Language extension with Word layout support:
1. Build the AL project first
2. Use the "AL: Create Word Layout" command
3. Select the report and it will generate a basic layout
4. Customize the generated layout as needed
