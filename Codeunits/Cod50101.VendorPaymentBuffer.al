codeunit 50101 VendorPaymentBuffer
{
    [EventSubscriber(ObjectType::Table, Database::"Vendor Payment Buffer", 'OnCopyFieldsToGenJournalLine', '', false, false)]
    local procedure OnCopyFieldsToGenJournalLine(PaymentBufferSource: Record "Vendor Payment Buffer"; var GenJournalLineTarget: Record "Gen. Journal Line")
    begin
        GenJournalLineTarget."External Document No." := PaymentBufferSource."Applies-to Ext. Doc. No.";
    end;


}
