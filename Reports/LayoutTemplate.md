# Word Layout Template Structure

## Header Section
```
WMS Sales Shipment per License Plate

Shipment No.: [ShipmentNo]
Date: [ShipmentDate]
Customer: [SelltoCustomerNo] - [SelltoCustomerName]
```

## Data Table
| Pallet | License Plate | Item | Customer Ref | PCS | Cases | Pallet Cases | L | W | H | Weight | UoM |
|--------|---------------|------|--------------|-----|-------|-------------|---|---|---|--------|-----|
| [PalletCounterText] | [LicensePlateNo] | [ItemNo] | [CustomerItemReference] | [PickedPCS] | [NumberofCases] | [PalletCaseQty] | [ShipmentLength] | [ShipmentWidth] | [ShipmentHeight] | [ShipmentWeight] | [WeightUnitofMeasure] |

## Content Control Mapping
- ShipmentNo → ShipmentNo
- ShipmentDate → ShipmentDate  
- SelltoCustomerNo → SelltoCustomerNo
- SelltoCustomerName → SelltoCustomerName
- PalletCounterText → PalletCounterText
- LicensePlateNo → LicensePlateNo
- ItemNo → ItemNo
- CustomerItemReference → CustomerItemReference
- PickedPCS → PickedPCS
- NumberofCases → NumberofCases
- PalletCaseQty → PalletCaseQty
- ShipmentLength → ShipmentLength
- ShipmentWidth → ShipmentWidth
- ShipmentHeight → ShipmentHeight
- ShipmentWeight → ShipmentWeight
- WeightUnitofMeasure → WeightUnitofMeasure

## Instructions
1. Create a new Word document
2. Add the header section with content controls for each field
3. Create a table with headers as shown
4. In the data row, insert content controls with the exact names listed above
5. Set the data row to repeat for the dataset
6. Save as WmsSalesShipmentPerLP.docx in the Reports folder
