reportextension 50100 "FC Check Stub Check Stub" extends "Check (Stub/Check/Stub)"
{
    dataset
    {
        add(GenJnlLine)
        {
            column(dhbAcctNo; GenJnlLine."Account No.") { }
            column(dhbAcctNoCaption; 'Buy from Vendor No.') { }
            column(dhbAppliesToDocNoCaption; 'Applies-to Doc.') { }
            column(dhbBuyFromVendorNameCaption; BuyFromVendorNameCaptionLbl) { }
        }
        add(PrintSettledLoop)
        {
            column(dhbAppliesToDocNo; CurrentAppliesToDocNo) { }
            column(dhbBuyFromVendorName; CurrentBuyFromVendorName) { }
            column(dhbSig_1; 'P') { }
            column(dhbSig_2; 'S') { }
        }
        add(PrintCheck)
        {
            column(dhbWetSignatureRequired; WetSignatureRequired) { }
            column(dhbStubAppliesToDocNo1; StubAppliesToDocNo[1]) { }
            column(dhbStubAppliesToDocNo2; StubAppliesToDocNo[2]) { }
            column(dhbStubAppliesToDocNo3; StubAppliesToDocNo[3]) { }
            column(dhbStubAppliesToDocNo4; StubAppliesToDocNo[4]) { }
            column(dhbStubAppliesToDocNo5; StubAppliesToDocNo[5]) { }
            column(dhbStubAppliesToDocNo6; StubAppliesToDocNo[6]) { }
            column(dhbStubAppliesToDocNo7; StubAppliesToDocNo[7]) { }
            column(dhbStubAppliesToDocNo8; StubAppliesToDocNo[8]) { }
            column(dhbStubAppliesToDocNo9; StubAppliesToDocNo[9]) { }
            column(dhbStubAppliesToDocNo10; StubAppliesToDocNo[10]) { }
            column(dhbStubBuyFromVendorName1; StubBuyFromVendorName[1]) { }
            column(dhbStubBuyFromVendorName2; StubBuyFromVendorName[2]) { }
            column(dhbStubBuyFromVendorName3; StubBuyFromVendorName[3]) { }
            column(dhbStubBuyFromVendorName4; StubBuyFromVendorName[4]) { }
            column(dhbStubBuyFromVendorName5; StubBuyFromVendorName[5]) { }
            column(dhbStubBuyFromVendorName6; StubBuyFromVendorName[6]) { }
            column(dhbStubBuyFromVendorName7; StubBuyFromVendorName[7]) { }
            column(dhbStubBuyFromVendorName8; StubBuyFromVendorName[8]) { }
            column(dhbStubBuyFromVendorName9; StubBuyFromVendorName[9]) { }
            column(dhbStubBuyFromVendorName10; StubBuyFromVendorName[10]) { }
        }
        modify(GenJnlLine)
        {
            trigger OnAfterAfterGetRecord()
            begin
                HasGroupedJournalLine := false;
                if ApplyMethod <> ApplyMethod::MoreLinesOneEntry then
                    exit;

                GroupedJournalLine.Reset();
                GroupedJournalLine.SetCurrentKey("Journal Template Name", "Journal Batch Name", "Posting Date", "Document No.");
                GroupedJournalLine.SetRange("Journal Template Name", GenJnlLine."Journal Template Name");
                GroupedJournalLine.SetRange("Journal Batch Name", GenJnlLine."Journal Batch Name");
                GroupedJournalLine.SetRange("Posting Date", GenJnlLine."Posting Date");
                GroupedJournalLine.SetRange("Document No.", GenJnlLine."Document No.");
                GroupedJournalLine.SetRange("Account Type", GenJnlLine."Account Type");
                GroupedJournalLine.SetRange("Account No.", GenJnlLine."Account No.");
                GroupedJournalLine.SetRange("Bal. Account Type", GenJnlLine."Bal. Account Type");
                GroupedJournalLine.SetRange("Bal. Account No.", GenJnlLine."Bal. Account No.");
                GroupedJournalLine.SetRange("Bank Payment Type", GenJnlLine."Bank Payment Type");
                HasGroupedJournalLine := GroupedJournalLine.FindFirst();
            end;
        }
        modify(CheckPages)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Clear(StubAppliesToDocNo);
                Clear(StubBuyFromVendorName);
            end;
        }
        modify(PrintSettledLoop)
        {
            trigger OnBeforeAfterGetRecord()
            begin
                //Clear(CurrentAppliesToDocNo); //Vic
                //Clear(StubAppliesToDocNo); //Vic

            end;

            trigger OnAfterAfterGetRecord()
            begin
                //Clear(CurrentAppliesToDocNo);
                // Clear(CurrentBuyFromVendorName);
                if ApplyMethod = ApplyMethod::MoreLinesOneEntry then begin
                    if HasGroupedJournalLine then begin
                        CurrentAppliesToDocNo := GroupedJournalLine."Applies-to Doc. No.";
                        CurrentBuyFromVendorName := GetBuyFromVendorName(GroupedJournalLine);
                        HasGroupedJournalLine := GroupedJournalLine.Next() <> 0;
                    end;
                end else begin
                    CurrentAppliesToDocNo := GenJnlLine."Applies-to Doc. No.";
                    CurrentBuyFromVendorName := GetBuyFromVendorName(GenJnlLine);
                end;

                //Message('Current Applies-to Doc. No.: %1 \ Stub2LineNo: %2', CurrentAppliesToDocNo, Stub2LineNo);
                StubAppliesToDocNo[Stub2LineNo] := CurrentAppliesToDocNo;
                StubBuyFromVendorName[Stub2LineNo] := CurrentBuyFromVendorName;
            end;
        }
        modify(PrintCheck)
        {
            trigger OnBeforeAfterGetRecord()
            var
                StubLineIndex: Integer;
            begin
                for StubLineIndex := 1 to ArrayLen(StubAppliesToDocNo) do
                    Stub2PostingDesc[StubLineIndex] := StubAppliesToDocNo[StubLineIndex];
            end;

            trigger OnAfterAfterGetRecord()
            begin
                WetSignatureRequired :=
                    (GenJnlLine."Bal. Account Type" = GenJnlLine."Bal. Account Type"::"Bank Account") and
                    (((GenJnlLine."Bal. Account No." = 'UCB-GO') and (TotalLineAmount > 200000)) or
                     ((GenJnlLine."Bal. Account No." = 'UCB-FC') and (TotalLineAmount > 50000)));
            end;
        }
    }
    rendering
    {
        layout(FC_CheckStubCheckStub)
        {
            Type = RDLC;
            LayoutFile = 'FC_CheckStubCheckStub.rdl';
        }
    }
    var
        GroupedJournalLine: Record "Gen. Journal Line";
        CurrentAppliesToDocNo: Code[20];
        StubAppliesToDocNo: array[10] of Code[20];
        CurrentBuyFromVendorName: Text[100];
        StubBuyFromVendorName: array[10] of Text[100];
        BuyFromVendorNameCaptionLbl: Label 'Buy-from Vendor Name';
        HasGroupedJournalLine: Boolean;
        WetSignatureRequired: Boolean;
        dhbSig_1: text[5];
        dhbSig_2: text[5];

    local procedure GetBuyFromVendorName(JournalLine: Record "Gen. Journal Line"): Text[100]
    var
        PurchInvHeader: Record "Purch. Inv. Header";
        PurchCrMemoHeader: Record "Purch. Cr. Memo Hdr.";
        AppliedVendorLedgerEntry: Record "Vendor Ledger Entry";
        BuyFromVendor: Record Vendor;
        HasAppliedVendorLedgerEntry: Boolean;
    begin
        if (BalancingType <> BalancingType::Vendor) or (JournalLine."Applies-to Doc. No." = '') then
            exit('');

        if not (JournalLine."Applies-to Doc. Type" in
                [JournalLine."Applies-to Doc. Type"::Invoice, JournalLine."Applies-to Doc. Type"::"Credit Memo"])
        then
            exit('');

        AppliedVendorLedgerEntry.SetCurrentKey("Document No.");
        AppliedVendorLedgerEntry.SetRange("Document Type", JournalLine."Applies-to Doc. Type");
        AppliedVendorLedgerEntry.SetRange("Document No.", JournalLine."Applies-to Doc. No.");
        AppliedVendorLedgerEntry.SetRange("Vendor No.", BalancingNo);
        HasAppliedVendorLedgerEntry := AppliedVendorLedgerEntry.FindFirst();

        case JournalLine."Applies-to Doc. Type" of
            JournalLine."Applies-to Doc. Type"::Invoice:
                if PurchInvHeader.Get(JournalLine."Applies-to Doc. No.") then
                    if PurchInvHeader."Pay-to Vendor No." = BalancingNo then
                        if (not HasAppliedVendorLedgerEntry) or (PurchInvHeader."Vendor Ledger Entry No." = 0) or
                           (PurchInvHeader."Vendor Ledger Entry No." = AppliedVendorLedgerEntry."Entry No.")
                        then
                            exit(PurchInvHeader."Buy-from Vendor Name");

            JournalLine."Applies-to Doc. Type"::"Credit Memo":
                if PurchCrMemoHeader.Get(JournalLine."Applies-to Doc. No.") then
                    if PurchCrMemoHeader."Pay-to Vendor No." = BalancingNo then
                        if (not HasAppliedVendorLedgerEntry) or (PurchCrMemoHeader."Vendor Ledger Entry No." = 0) or
                           (PurchCrMemoHeader."Vendor Ledger Entry No." = AppliedVendorLedgerEntry."Entry No.")
                        then
                            exit(PurchCrMemoHeader."Buy-from Vendor Name");
        end;

        if HasAppliedVendorLedgerEntry and (AppliedVendorLedgerEntry."Buy-from Vendor No." <> '') then begin
            BuyFromVendor.Get(AppliedVendorLedgerEntry."Buy-from Vendor No.");
            exit(BuyFromVendor.Name);
        end;

        exit('');
    end;
}