reportextension 50901 "WMSPOC Int. Pkg. Probe" extends "DSHIP Sample Int. Pkg. Report"
{
    dataset
    {
        add("diLPHeader")
        {
            column(ProbeText; 'Extension active')
            {
            }
            column(ProbeFlag; true)
            {
            }
        }
    }
}
