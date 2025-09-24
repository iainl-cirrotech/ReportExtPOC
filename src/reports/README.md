# Sales Shipment with Pallet Dimensions Report

## Purpose
Report 50906 "Sales Shipment w/Pallet Dim" produces a customized sales shipment report that shows detailed information at the license plate (pallet) level. Unlike the standard Sales Shipment report (1308) which consolidates quantities by item, this report maintains separate sections for each license plate with its dimensional data and weight information.

## Data Sources
The report uses the following key data sources:

### Primary Tables
- **Warehouse Shipment Header** (7320) - Root shipment information
- **Warehouse Shipment Line** (7321) - Shipment line details
- **IWX LP Header** (23044330) - License plate dimensions and weight data
- **IWX LP Line** (23044331) - Item quantities per license plate

### Supporting Tables
- **Item Reference** (5777) - Customer item references
- **Item Unit of Measure** (5404) - Case and pallet quantity calculations
- **Sales Header** - Customer and ship-to information
- **Item** - Item descriptions

## Report Structure
The report is organized hierarchically:
1. **Shipment Header** - Company info, shipment details, customer information
2. **License Plate Groups** - One section per license plate with:
   - License plate number and pallet counter ("1 of 3" format)
   - Dimensions (length, width, height)
   - Weight and weight unit of measure
3. **Item Lines** - Under each license plate:
   - Item number, description, lot number
   - Customer item reference
   - Quantities: Total picked PCS, case qty, number of cases, pallet case qty

## Key Features
- **Non-consolidated output** - Each license plate appears as a separate section
- **Dimensional data** - Physical dimensions and weight per license plate
- **Case mathematics** - Automatic calculation of case quantities and conversions
- **Pallet numbering** - Sequential numbering within shipment ("X of Y")
- **Customer references** - Links to customer-specific item codes
- **Error validation** - Checks for missing required data and provides clear error messages

## Usage
1. Navigate to the report from Reports & Analysis
2. Filter by Shipment No. and/or Posting Date
3. Option to show only posted shipments
4. Generate Word layout output with professional formatting

## Layout
Uses Word layout (SalesShipmentWithPalletDimensions.docx) with:
- Company header and shipment information
- Grouped sections per license plate
- Tabular item details under each license plate
- Professional formatting suitable for customer distribution
