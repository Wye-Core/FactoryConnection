pageextension 50100 VendorListRemitToCodeExt extends "Vendor List"
{
    actions
    {
        addlast(Processing)
        {
            action(UpdateVLERemitToCode)
            {
                ApplicationArea = All;
                Caption = 'Update VLE Remit-to Code';
                Image = UpdateDescription;
                ToolTip = 'Update the Remit-to Code on open vendor ledger entries for vendors matching the current filters.';

                trigger OnAction()
                begin
                    Report.RunModal(Report::"Update VLE Remit-to Code", true, false, Rec);
                end;
            }
        }
    }
}
