codeunit 50010 "E Way Bill"
{
    Permissions = TableData 23 = rim,
                  TableData 112 = rim;

    trigger OnRun()
    begin
        TokenCreate;
        //GetGSTDistance('201310','389350');
    end;

    var
        EwaySetup: Record 50091;
        JSonMgt: Codeunit 50011;
        // String: DotNet String;
        // HttpWebRequest: DotNet HttpWebRequest;
        // HttpWebResponse: DotNet WebResponse;
        // StreamReader: DotNet StreamReader;
        //TempPostExchFieldRec: Record 50385;
        InStream: InStream;
        OutStream: OutStream;
        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;
        RequestText: text;
        RecCust: Record 18;
        SalesInvoiceHeader: Record 112;
        PostingDate: Date;
        CGSTAMT: Decimal;
        CGSTRate: Decimal;
        GSTTax: Record "Detailed GST Ledger Entry";
        SGSTAMT: Decimal;
        GSTTax2: Record "Detailed GST Ledger Entry";
        SGSTRate: Decimal;
        IGSTAMT: Decimal;
        GSTTax1: Record "Detailed GST Ledger Entry";
        IGSTRate: Decimal;
        Cust2: Record 18;
        ShipToGSTINNo: Text;
        RecVendor: Record 23;
        Cust4: Record 18;
        TotalGstAmt: Decimal;
        TotalAssValue: Decimal;
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
        CGSTAMT2: Decimal;
        SGSTAMT2: Decimal;
        IGSTAMT2: Decimal;
        TaxableAmount: Decimal;
        Cust5: Record 18;
        ActtoStateCode: Code[50];
        TokenID2: Text;
        // TempPostingExchField: Record 50385;
        // TempPostingExchField2: Record 50385;
        DistKM: Text;
        Location: Record 14;
        FromShiptoCode: Code[10];
        SalesInvoiceLine2: Record 113;
        Vendor: Record 23;
        TranspoterName: Text;


    procedure TokenCreate() TokenId: Text
    var
        lCustCreated: Boolean;
        lStrPos: Integer;
        lFirstName: Text[50];
        lLastName: Text[50];
        JsonObj: JsonObject;
    begin
        EwaySetup.GET;
        // JSonMgt.StartJSon;
        // JSonMgt.AddToJSon('email', EwaySetup.Username);
        // JSonMgt.AddToJSon('password', EwaySetup.Password);
        // JSonMgt.EndJSon;
        JsonObj.Add('email', EWaySetup.Username);
        JsonObj.Add('password', EWaySetup.Password);
        JsonObj.WriteTo(RequestText);
        MESSAGE('%1', RequestText);

        // String := String.Copy(JSonMgt.GetJSon);
        // MESSAGE('%1', String);

        JSonMgt.UploadJSon2(EwaySetup."Token Login", RequestText, 'POST');//PUT
        MESSAGE('%1', RequestText);
        TokenId := COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'token'), 1, 200);
        TokenID2 := COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'token'), 201, 250);
        EwaySetup.Password1 := TokenId;
        EwaySetup.Password2 := TokenID2;
        EwaySetup.MODIFY();
        EXIT(DELCHR(TokenId, '=', '"'));
    end;


    procedure EwayBillGenerate(SalesInvoiceHeader: Record 112): Boolean
    var
        Location: Record 14;
        Customer: Record 18;
        SalesInvoiceLine: Record 113;
        RecState: Record State;
        RecState2: Record State;
        Date: Integer;
        Month: Integer;
        Year: Integer;
        ComInfo: Record 79;
    begin
        TokenCreate();
        Date := DATE2DMY(SalesInvoiceHeader."Posting Date", 1);
        Month := DATE2DMY(SalesInvoiceHeader."Posting Date", 2);
        Year := DATE2DMY(SalesInvoiceHeader."Posting Date", 3);

        RequiredEwayBill(SalesInvoiceHeader);
        EwaySetup.GET;
        //JSonMgt.StartJSon;
        JSonMgt.Initialize();
        JSonMgt.AddToJSon('supplyType', 'O');
        JSonMgt.AddToJSon('subSupplyType', '1');
        JSonMgt.AddToJSon('docType', 'INV');
        JSonMgt.AddToJSon('docNo', SalesInvoiceHeader."No.");
        JSonMgt.AddToJSon('invType', 'B2B');
        JSonMgt.AddToJSon('docDate', FORMAT(Date) + '/' + FORMAT(Month) + '/' + FORMAT(Year));
        JSonMgt.AddToJSonRaw('transactionType', 4);//CHANGE value from 1 to 4
        JSonMgt.AddToJSonRaw('referencInum', 'null');
        JSonMgt.AddToJSonRaw('referenceIdt', 'null');
        IF Location.GET(SalesInvoiceHeader."Location Code") THEN;
        JSonMgt.AddToJSon('fromGstin', Location."GST Registration No.");
        ComInfo.GET;
        JSonMgt.AddToJSon('fromTrdName', ComInfo.Name);
        JSonMgt.AddToJSonRaw('dispatchFromGstin', 'null');
        JSonMgt.AddToJSon('dispatchFromTradeName', Location.Name);
        JSonMgt.AddToJSon('fromAddr1', Location.Address);
        JSonMgt.AddToJSon('fromAddr2', Location."Address 2");
        JSonMgt.AddToJSon('fromPlace', Location.City);
        IF RecState.GET(Location."State Code") THEN
            JSonMgt.AddToJSon('fromStateCode', RecState."State Code (GST Reg. No.)");
        JSonMgt.AddToJSonRaw('fromPincode', Location."Post Code");
        IF Customer.GET(SalesInvoiceHeader."Bill-to Customer No.") THEN;
        JSonMgt.AddToJSon('toGstin', Customer."GST Registration No.");
        JSonMgt.AddToJSon('toTrdName', Customer.Name);
        ShipToGSTINNo := Customer."GST Registration No.";
        IF SalesInvoiceHeader."Ship-to Code" = '' THEN BEGIN
            IF Cust4.GET(SalesInvoiceHeader."Bill-to Customer No.") THEN BEGIN
                JSonMgt.AddToJSonRaw('shipToGstin', 'null');//Cust4."GST Registration No.");
                JSonMgt.AddToJSon('shipToTradeName', SalesInvoiceHeader."Bill-to Name");
                JSonMgt.AddToJSon('toAddr1', SalesInvoiceHeader."Bill-to Address");
                JSonMgt.AddToJSon('toAddr2', SalesInvoiceHeader."Bill-to Address 2");
                JSonMgt.AddToJSon('toPlace', SalesInvoiceHeader."Bill-to City");
                JSonMgt.AddToJSonRaw('toPincode', SalesInvoiceHeader."Bill-to Post Code");
                IF RecState2.GET(Cust4."State Code") THEN
                    JSonMgt.AddToJSon('toStateCode', RecState2."State Code (GST Reg. No.)");
            END;
        END
        ELSE BEGIN
            JSonMgt.AddToJSonRaw('shipToGstin', 'null');//Cust4."GST Registration No.");
            JSonMgt.AddToJSon('shipToTradeName', SalesInvoiceHeader."Ship-to Name");
            JSonMgt.AddToJSon('toAddr1', SalesInvoiceHeader."Ship-to Address");
            JSonMgt.AddToJSon('toAddr2', SalesInvoiceHeader."Ship-to Address 2");
            JSonMgt.AddToJSon('toPlace', SalesInvoiceHeader."Ship-to City");
            JSonMgt.AddToJSonRaw('toPincode', SalesInvoiceHeader."Ship-to Post Code");
            IF Cust4.GET(SalesInvoiceHeader."Bill-to Customer No.") THEN
                IF RecState2.GET(Cust4."State Code") THEN
                    JSonMgt.AddToJSon('toStateCode', RecState2."State Code (GST Reg. No.)");
        END;
        SalesInvoiceHeader.CALCFIELDS(Amount);//"Amount to Customer"
        TotalAssValue := 0;
        SalesInvoiceLine2.RESET;
        SalesInvoiceLine2.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        // SalesInvoiceLine2.SETFILTER("Total GST Amount", '<>%1', 0);
        IF SalesInvoiceLine2.FINDFIRST THEN BEGIN
            REPEAT
                TotalAssValue += SalesInvoiceLine2."Line Amount";//"GST Base Amount"
            UNTIL SalesInvoiceLine2.NEXT = 0;
        END;

        CGSTAMT2 := 0;
        DetailedGSTLedgerEntry.RESET;
        DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("Entry Type", DetailedGSTLedgerEntry."Entry Type"::"Initial Entry");
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST Component Code" = 'CGST' THEN
                    CGSTAMT2 += ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        SGSTAMT2 := 0;
        DetailedGSTLedgerEntry.RESET;
        DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("Entry Type", DetailedGSTLedgerEntry."Entry Type"::"Initial Entry");
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST Component Code" = 'SGST' THEN
                    SGSTAMT2 += ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        IGSTAMT2 := 0;
        DetailedGSTLedgerEntry.RESET;
        DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("Entry Type", DetailedGSTLedgerEntry."Entry Type"::"Initial Entry");
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST Component Code" = 'IGST' THEN
                    IGSTAMT2 += ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        TotalGstAmt := IGSTAMT2 + SGSTAMT2 + CGSTAMT2;

        JSonMgt.AddToJSonRaw('totInvValue', ROUND(SalesInvoiceHeader.Amount + TotalGstAmt, 0.01));//"Amount to Customer"
        JSonMgt.AddToJSonRaw('totalValue', ROUND(TotalAssValue, 0.01));
        JSonMgt.AddToJSonRaw('cgstValue', ROUND(CGSTAMT2, 1));
        JSonMgt.AddToJSonRaw('sgstValue', ROUND(SGSTAMT2, 1));
        JSonMgt.AddToJSonRaw('igstValue', ROUND(IGSTAMT2, 1));
        JSonMgt.AddToJSonRaw('cessValue', 0);
        JSonMgt.AddToJSonRaw('cessNonAdvolValue', 0);
        JSonMgt.AddToJSonRaw('otherValue', 0);
        IF SalesInvoiceHeader."Vehicle No." <> '' THEN
            JSonMgt.AddToJSonRaw('transMode', '1')
        ELSE
            JSonMgt.AddToJSonRaw('transMode', 'null');
        JSonMgt.AddToJSonRaw('transDistance', SalesInvoiceHeader."Distance (Km)");
        JSonMgt.AddToJSon('transDocDate', FORMAT(Date) + '/' + FORMAT(Month) + '/' + FORMAT(Year));
        JSonMgt.AddToJSonRaw('transDocNo', 'null');
        IF SalesInvoiceHeader."Courier Doc. No." <> '' THEN
            JSonMgt.AddToJSon('transporterId', SalesInvoiceHeader."Courier Doc. No.")
        ELSE////21/07/23
            JSonMgt.AddToJSonRaw('transporterId', '06AAPCS9575E1ZR');//'null' Himanshu21042026
        JSonMgt.AddToJSon('transporterName', SalesInvoiceHeader."Transport Method");

        JSonMgt.AddToJSon('vehicleNo', SalesInvoiceHeader."Vehicle No.");//SalesInvoiceHeader."Vehicle No."  Himanshu21042026
        IF RecState.GET(Location."State Code") THEN
            JSonMgt.AddToJSon('actFromStateCode', RecState."State Code (GST Reg. No.)");

        IF RecState2.GET(SalesInvoiceHeader.State) THEN
            ActtoStateCode := RecState2."State Code (GST Reg. No.)";
        JSonMgt.AddToJSon('actToStateCode', RecState2."State Code (GST Reg. No.)");
        JSonMgt.AddToJSon('vehicleType', 'R');

        SalesInvoiceLine.RESET();
        SalesInvoiceLine.SETFILTER("Document No.", '%1', SalesInvoiceHeader."No.");
        SalesInvoiceLine.SETFILTER(Quantity, '<>%1', 0);
        SalesInvoiceLine.SETFILTER("No.", '<>%1', '6905051');
        IF SalesInvoiceLine.FINDFIRST THEN BEGIN
            JSonMgt.StartJsonArray2('itemList');
            REPEAT
                JSonMgt.StartJSon;
                JSonMgt.AddToJSon('productName', SalesInvoiceLine.Description);
                JSonMgt.AddToJSon('productDesc', SalesInvoiceLine.Description);

                //
                CGSTAMT := 0;
                GSTTax.RESET;
                GSTTax.SETRANGE(GSTTax."Document No.", SalesInvoiceLine."Document No.");
                GSTTax.SETRANGE(GSTTax."Entry Type", GSTTax."Entry Type"::"Initial Entry");
                IF GSTTax.FINDFIRST THEN
                    REPEAT
                        IF GSTTax."GST Component Code" = 'CGST' THEN
                            CGSTAMT += ABS(ROUND(GSTTax."GST Amount", 1));
                    UNTIL GSTTax.NEXT = 0;

                CGSTRate := 0;
                GSTTax.RESET;
                GSTTax.SETRANGE(GSTTax."Document No.", SalesInvoiceLine."Document No.");
                GSTTax.SETRANGE(GSTTax."Entry Type", GSTTax."Entry Type"::"Initial Entry");
                IF GSTTax.FINDFIRST THEN
                    REPEAT
                        IF GSTTax."GST Component Code" = 'CGST' THEN
                            CGSTRate := GSTTax."GST %";
                    UNTIL GSTTax.NEXT = 0;

                SGSTAMT := 0;
                GSTTax2.RESET;
                GSTTax2.SETRANGE(GSTTax2."Document No.", SalesInvoiceLine."Document No.");
                GSTTax2.SETRANGE(GSTTax2."Entry Type", GSTTax2."Entry Type"::"Initial Entry");
                IF GSTTax2.FINDFIRST THEN
                    REPEAT
                        IF GSTTax2."GST Component Code" = 'SGST' THEN
                            SGSTAMT += ABS(ROUND(GSTTax2."GST Amount", 1));
                    UNTIL GSTTax2.NEXT = 0;
                SGSTRate := 0;
                GSTTax2.RESET;
                GSTTax2.SETRANGE(GSTTax2."Document No.", SalesInvoiceLine."Document No.");
                GSTTax2.SETRANGE(GSTTax2."Entry Type", GSTTax2."Entry Type"::"Initial Entry");
                IF GSTTax2.FINDFIRST THEN
                    REPEAT
                        IF GSTTax2."GST Component Code" = 'SGST' THEN
                            SGSTRate := GSTTax2."GST %";
                    UNTIL GSTTax2.NEXT = 0;

                IGSTAMT := 0;
                GSTTax1.RESET;
                GSTTax1.SETRANGE(GSTTax1."Document No.", SalesInvoiceLine."Document No.");
                GSTTax1.SETRANGE(GSTTax1."Entry Type", GSTTax1."Entry Type"::"Initial Entry");
                IF GSTTax1.FINDFIRST THEN
                    REPEAT
                        IF GSTTax1."GST Component Code" = 'IGST' THEN
                            IGSTAMT += ABS(ROUND(GSTTax1."GST Amount", 1));
                    UNTIL GSTTax1.NEXT = 0;
                IGSTRate := 0;
                GSTTax1.RESET;
                GSTTax1.SETRANGE(GSTTax1."Document No.", SalesInvoiceLine."Document No.");
                GSTTax1.SETRANGE(GSTTax1."Entry Type", GSTTax1."Entry Type"::"Initial Entry");
                IF GSTTax1.FINDFIRST THEN
                    REPEAT
                        IF GSTTax1."GST Component Code" = 'IGST' THEN
                            IGSTRate := GSTTax1."GST %";
                    UNTIL GSTTax1.NEXT = 0;


                JSonMgt.AddToJSon('hsnCode', SalesInvoiceLine."HSN/SAC Code");
                JSonMgt.AddToJSonRaw('quantity', SalesInvoiceLine.Quantity);
                JSonMgt.AddToJSon('qtyUnit', 'NOS');
                TaxableAmount := GetTotalGSTBaseAmt(SalesInvoiceLine."Document No.", SalesInvoiceLine."No.");
                JSonMgt.AddToJSon('taxableAmount', ROUND((TaxableAmount), 0.01));
                JSonMgt.AddToJSon('sgstRate', SGSTRate);
                JSonMgt.AddToJSon('cgstRate', CGSTRate);
                JSonMgt.AddToJSon('igstRate', IGSTRate);
                JSonMgt.AddToJSon('cessRate', 0);
                JSonMgt.AddToJSon('cessNonAdvol', 0);
                JSonMgt.AddToJSon('txp', 'T');
                JSonMgt.EndJSon();
            UNTIL SalesInvoiceLine.NEXT = 0;
            //JSonMgt.EndJSonArray;

        END;
        JSonMgt.AddToJSonRaw('companyId', 'null');
        JSonMgt.AddToJSon('userGstin', Location."GST Registration No.");
        JSonMgt.AddToJSon('forceDuplicateCheck', 'true');
        JSonMgt.EndJSon();

        EwaySetup.GET();
        RequestText := JSonMgt.GetJSon();
        // RequestText := RequestText.Copy(JSonMgt.GetJSon);
        MESSAGE('%1', RequestText);
        JSonMgt.UploadJSon2(EwaySetup."E- Way Url", RequestText, 'POST');//UploadJSon    POST
        MESSAGE('%1', RequestText);
        SalesInvoiceHeader."E-Way Bill No." := JSonMgt.ReadFirstJSonValue(RequestText, 'ewbNo');
        SalesInvoiceHeader.Modify(true);
        // CLEAR(TempPostExchFieldRec);
        // TempPostExchFieldRec.DELETEALL;
        // JSonMgt.ReadJSon(String, TempPostExchFieldRec);//21/07/23
        // TempPostExchFieldRec.SETRANGE("Node ID", 'response.ewbNo');
        // IF TempPostExchFieldRec.FINDFIRST THEN BEGIN
        //     SalesInvoiceHeader."E-Way Bill No." := TempPostExchFieldRec.Value;
        //     SalesInvoiceHeader.MODIFY;
        // END;
    end;

    local procedure RequiredEwayBill(SalesInvoiceHeader: Record 112)
    begin
        SalesInvoiceHeader.TESTFIELD("E-Way Bill No.", '');
        SalesInvoiceHeader.TESTFIELD("GST Bill-to State Code");
        //  SalesInvoiceHeader.TESTFIELD("GST Ship-to State Code");
        SalesInvoiceHeader.TESTFIELD("Ship-to Post Code");
        SalesInvoiceHeader.TESTFIELD("Bill-to Post Code");
    end;

    local procedure TotalFreightQty(DocNo: Code[40]) TotalQty: Decimal
    var
        SalesInvoiceLine: Record 113;
    begin
        SalesInvoiceLine.RESET;
        SalesInvoiceLine.SETRANGE("Document No.", DocNo);
        IF SalesInvoiceLine.FINDFIRST THEN BEGIN
            REPEAT
                TotalQty += SalesInvoiceLine.Quantity;
            UNTIL SalesInvoiceLine.NEXT = 0;
        END;
        EXIT(TotalQty);
    end;

    procedure TransferEwayBillGenerate(TransferShipmentHeader: Record 5744): Boolean
    var
        Location: Record 14;
        Customer: Record 18;
        TransferShipmentLine: Record 5745;
        RecState: Record State;
        RecState2: Record State;
        Date: Integer;
        Month: Integer;
        Year: Integer;
        Location2: Record 14;
        TotalTransferValue: Decimal;
    begin
        Date := DATE2DMY(TransferShipmentHeader."Posting Date", 1);
        Month := DATE2DMY(TransferShipmentHeader."Posting Date", 2);
        Year := DATE2DMY(TransferShipmentHeader."Posting Date", 3);

        RequiredEwayBill(SalesInvoiceHeader);
        EwaySetup.GET;
        JSonMgt.StartJSon;
        JSonMgt.AddToJSon('supplyType', 'O');
        JSonMgt.AddToJSon('subSupplyType', '1');
        JSonMgt.AddToJSon('docType', 'INV');
        JSonMgt.AddToJSon('docNo', TransferShipmentHeader."No.");
        JSonMgt.AddToJSon('invType', 'B2B');
        JSonMgt.AddToJSon('docDate', FORMAT(Date) + '/' + FORMAT(Month) + '/' + FORMAT(Year));  //'19/10/2018'
        JSonMgt.AddToJSonRaw('transactionType', 4);
        JSonMgt.AddToJSonRaw('referencInum', 'null');
        JSonMgt.AddToJSonRaw('referenceIdt', 'null');
        IF Location.GET(TransferShipmentHeader."Transfer-from Code") THEN;
        JSonMgt.AddToJSon('fromGstin', Location."GST Registration No.");
        JSonMgt.AddToJSon('fromTrdName', Location.Name);
        JSonMgt.AddToJSonRaw('dispatchFromGstin', 'null');//Location."GST Registration No.");
        JSonMgt.AddToJSon('dispatchFromTradeName', Location.Name);
        JSonMgt.AddToJSon('fromAddr1', Location.Address);
        JSonMgt.AddToJSon('fromAddr2', '');
        JSonMgt.AddToJSon('fromPlace', Location.City);
        IF RecState.GET(Location."State Code") THEN
            JSonMgt.AddToJSon('fromStateCode', RecState."State Code (GST Reg. No.)");
        JSonMgt.AddToJSonRaw('fromPincode', Location."Post Code");
        IF Location2.GET(TransferShipmentHeader."Transfer-to Code") THEN;
        JSonMgt.AddToJSon('toGstin', Location2."GST Registration No.");
        JSonMgt.AddToJSon('toTrdName', Location2.Name);
        JSonMgt.AddToJSonRaw('shipToGstin', 'null');//Cust4."GST Registration No.");
        JSonMgt.AddToJSon('shipToTradeName', Location2.Name);
        JSonMgt.AddToJSon('toAddr1', Location2.Address);
        JSonMgt.AddToJSon('toAddr2', '');
        JSonMgt.AddToJSon('toPlace', Location2.City);
        JSonMgt.AddToJSonRaw('toPincode', Location2."Post Code");
        IF RecState2.GET(Location2."State Code") THEN;
        JSonMgt.AddToJSon('toStateCode', RecState2."State Code (GST Reg. No.)");

        TotalAssValue := 0;
        TotalTransferValue := 0;
        TransferShipmentLine.RESET;
        TransferShipmentLine.SETRANGE("Document No.", TransferShipmentHeader."No.");
        //TransferShipmentLine.SETFILTER("Total GST Amount", '<>%1', 0); //Himanshu 040426
        IF TransferShipmentLine.FINDFIRST THEN BEGIN
            REPEAT
                TotalAssValue += TransferShipmentLine.Amount;
            //TotalTransferValue += TransferShipmentLine.Amount + TransferShipmentLine."Total GST Amount" + TransferShipmentLine."Charges to Transfer"; //Himanshu 040426
            UNTIL TransferShipmentLine.NEXT = 0;
        END;

        CGSTAMT2 := 0;
        DetailedGSTLedgerEntry.RESET;
        DetailedGSTLedgerEntry.SETRANGE("Document No.", TransferShipmentHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("Entry Type", DetailedGSTLedgerEntry."Entry Type"::"Initial Entry");
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST Component Code" = 'CGST' THEN
                    CGSTAMT2 += ABS(ROUND(DetailedGSTLedgerEntry."GST Amount", 1));
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        SGSTAMT2 := 0;
        DetailedGSTLedgerEntry.RESET;
        DetailedGSTLedgerEntry.SETRANGE("Document No.", TransferShipmentHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("Entry Type", DetailedGSTLedgerEntry."Entry Type"::"Initial Entry");
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST Component Code" = 'SGST' THEN
                    SGSTAMT2 += ABS(ROUND(DetailedGSTLedgerEntry."GST Amount", 1));
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        IGSTAMT2 := 0;
        DetailedGSTLedgerEntry.RESET;
        DetailedGSTLedgerEntry.SETRANGE("Document No.", TransferShipmentHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("Entry Type", DetailedGSTLedgerEntry."Entry Type"::"Initial Entry");
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST Component Code" = 'IGST' THEN
                    IGSTAMT2 += ABS(ROUND(DetailedGSTLedgerEntry."GST Amount", 1));
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        JSonMgt.AddToJSonRaw('totInvValue', ROUND(SalesInvoiceHeader.Amount, 0.01));
        JSonMgt.AddToJSonRaw('totalValue', ROUND(TotalAssValue, 0.01));
        JSonMgt.AddToJSonRaw('cgstValue', CGSTAMT2);
        JSonMgt.AddToJSonRaw('sgstValue', SGSTAMT2);
        JSonMgt.AddToJSonRaw('igstValue', IGSTAMT2);
        JSonMgt.AddToJSonRaw('cessValue', 0);
        JSonMgt.AddToJSonRaw('cessNonAdvolValue', 0);
        JSonMgt.AddToJSonRaw('otherValue', 0);
        JSonMgt.AddToJSonRaw('transMode', 1);
        //JSonMgt.AddToJSonRaw('transDistance',TransferShipmentHeader."Transfer Owener");//21/07/23
        JSonMgt.AddToJSon('transDocDate', FORMAT(Date) + '/' + FORMAT(Month) + '/' + FORMAT(Year));
        IF TransferShipmentHeader."LR/RR No." <> '' THEN
            JSonMgt.AddToJSon('transDocNo', TransferShipmentHeader."LR/RR No.")
        ELSE
            JSonMgt.AddToJSonRaw('transDocNo', 'null');
        IF RecVendor.GET(TransferShipmentHeader."Shipping Agent Code") THEN
            IF RecVendor."GST Registration No." <> '' THEN
                JSonMgt.AddToJSon('transporterId', RecVendor."GST Registration No.")
            ELSE
                JSonMgt.AddToJSonRaw('transporterId', 'null');
        JSonMgt.AddToJSon('transporterName', TransferShipmentHeader."Mode of Transport");
        JSonMgt.AddToJSon('vehicleNo', TransferShipmentHeader."Vehicle No.");
        IF RecState.GET(Location."State Code") THEN
            JSonMgt.AddToJSon('actFromStateCode', RecState."State Code (GST Reg. No.)");
        IF RecState2.GET(Location2."State Code") THEN
            JSonMgt.AddToJSon('actToStateCode', RecState2."State Code (GST Reg. No.)");
        JSonMgt.AddToJSon('vehicleType', 'R');

        TransferShipmentLine.RESET;
        TransferShipmentLine.SETRANGE("Document No.", TransferShipmentHeader."No.");
        TransferShipmentLine.SETFILTER(Quantity, '<>%1', 0);
        IF TransferShipmentLine.FINDFIRST THEN BEGIN
            JSonMgt.StartJsonArray2('itemList');
            REPEAT
                JSonMgt.StartJSon;
                IF TransferShipmentLine."Item No." <> '' THEN
                    JSonMgt.AddToJSon('productName', TransferShipmentLine."Item No.")
                ELSE
                    JSonMgt.AddToJSon('productName', TransferShipmentLine.Description);
                IF TransferShipmentLine."Item No." <> '' THEN
                    JSonMgt.AddToJSon('productDesc', TransferShipmentLine."Item No.")
                ELSE
                    JSonMgt.AddToJSon('productDesc', TransferShipmentLine.Description);

                //

                CGSTAMT := 0;
                GSTTax.RESET;
                GSTTax.SETRANGE(GSTTax."Document No.", TransferShipmentLine."Document No.");
                GSTTax.SETRANGE(GSTTax."Entry Type", GSTTax."Entry Type"::"Initial Entry");

                IF GSTTax.FINDFIRST THEN
                    REPEAT
                        IF GSTTax."GST Component Code" = 'CGST' THEN
                            CGSTAMT += ABS(ROUND(GSTTax."GST Amount", 1));
                    UNTIL GSTTax.NEXT = 0;

                CGSTRate := 0;
                GSTTax.RESET;
                GSTTax.SETRANGE(GSTTax."Document No.", TransferShipmentLine."Document No.");
                GSTTax.SETRANGE(GSTTax."Entry Type", GSTTax."Entry Type"::"Initial Entry");
                IF GSTTax.FINDFIRST THEN
                    REPEAT
                        IF GSTTax."GST Component Code" = 'CGST' THEN
                            CGSTRate := GSTTax."GST %";
                    UNTIL GSTTax.NEXT = 0;

                SGSTAMT := 0;
                GSTTax2.RESET;
                GSTTax2.SETRANGE(GSTTax2."Document No.", TransferShipmentLine."Document No.");
                GSTTax2.SETRANGE(GSTTax2."Entry Type", GSTTax2."Entry Type"::"Initial Entry");

                IF GSTTax2.FINDFIRST THEN
                    REPEAT
                        IF GSTTax2."GST Component Code" = 'SGST' THEN
                            SGSTAMT += ABS(ROUND(GSTTax2."GST Amount", 1));
                    UNTIL GSTTax2.NEXT = 0;
                SGSTRate := 0;
                GSTTax2.RESET;
                GSTTax2.SETRANGE(GSTTax2."Document No.", TransferShipmentLine."Document No.");
                GSTTax2.SETRANGE(GSTTax2."Entry Type", GSTTax2."Entry Type"::"Initial Entry");
                IF GSTTax2.FINDFIRST THEN
                    REPEAT
                        IF GSTTax2."GST Component Code" = 'SGST' THEN
                            SGSTRate := GSTTax2."GST %";
                    UNTIL GSTTax2.NEXT = 0;

                IGSTAMT := 0;
                GSTTax1.RESET;
                GSTTax1.SETRANGE(GSTTax1."Document No.", TransferShipmentLine."Document No.");
                GSTTax1.SETRANGE(GSTTax1."Entry Type", GSTTax1."Entry Type"::"Initial Entry");

                IF GSTTax1.FINDFIRST THEN
                    REPEAT
                        IF GSTTax1."GST Component Code" = 'IGST' THEN
                            IGSTAMT += ABS(ROUND(GSTTax1."GST Amount", 1));
                    UNTIL GSTTax1.NEXT = 0;
                IGSTRate := 0;
                GSTTax1.RESET;
                GSTTax1.SETRANGE(GSTTax1."Document No.", TransferShipmentLine."Document No.");
                GSTTax1.SETRANGE(GSTTax1."Entry Type", GSTTax1."Entry Type"::"Initial Entry");

                IF GSTTax1.FINDFIRST THEN
                    REPEAT
                        IF GSTTax1."GST Component Code" = 'IGST' THEN
                            IGSTRate := GSTTax1."GST %";
                    UNTIL GSTTax1.NEXT = 0;


                JSonMgt.AddToJSon('hsnCode', TransferShipmentLine."HSN/SAC Code");
                JSonMgt.AddToJSonRaw('quantity', TransferShipmentLine.Quantity);
                JSonMgt.AddToJSon('qtyUnit', TransferShipmentLine."Unit of Measure Code");
                // TaxableAmount := ROUND(((TotalTransferFreightAmount(TransferShipmentLine."Document No.")) / (TotalTransferFreightQty(TransferShipmentLine."Document No."))
                // * TransferShipmentLine.Quantity), 0.01);
                JSonMgt.AddToJSon('taxableAmount', ROUND((TaxableAmount + TransferShipmentLine.Amount), 0.01));
                JSonMgt.AddToJSon('sgstRate', SGSTRate);
                JSonMgt.AddToJSon('cgstRate', CGSTRate);
                JSonMgt.AddToJSon('igstRate', IGSTRate);
                JSonMgt.AddToJSon('cessRate', 0);
                JSonMgt.AddToJSon('cessNonAdvol', 0);
                JSonMgt.AddToJSon('txp', 'T');
                JSonMgt.EndJSon;
            UNTIL TransferShipmentLine.NEXT = 0;
            JSonMgt.EndJSonArray;

        END;

        JSonMgt.AddToJSonRaw('companyId', 'null');
        JSonMgt.AddToJSon('userGstin', Location."GST Registration No.");
        JSonMgt.AddToJSon('forceDuplicateCheck', 'true');

        JSonMgt.EndJSon;
        RequestText := JSonMgt.GetJSon();
        // String := String.Copy(JSonMgt.GetJSon);
        JSonMgt.UploadJSon2(EwaySetup."E- Way Url", RequestText, 'POST');
        // MESSAGE('%1', String);

        // CLEAR(TempPostExchFieldRec);
        // TempPostExchFieldRec.DELETEALL;
        // TempPostExchFieldRec.SETRANGE("Node ID", 'response.ewbNo');
        // IF TempPostExchFieldRec.FINDFIRST THEN BEGIN
        //     TransferShipmentHeader.MODIFY;
        // END;
    end;

    local procedure TotalTransferFreightQty(DocNo: Code[40]) TotalQty: Decimal
    var
        TransferShipmentLine: Record 5745;
    begin
        TransferShipmentLine.RESET;
        TransferShipmentLine.SETRANGE("Document No.", DocNo);
        IF TransferShipmentLine.FINDFIRST THEN BEGIN
            REPEAT
                TotalQty += TransferShipmentLine.Quantity;
            UNTIL TransferShipmentLine.NEXT = 0;
        END;
        EXIT(TotalQty);
    end;


    procedure GetGSTNoInfo(GSTNo: Code[20])
    begin
        JSonMgt.CreateWebRequestForGSTNo(HttpWebRequest, 'https://taxpayer.irisgst.com/api/search?gstin=' + GSTNo, 'GET');
        // HttpWebResponse := HttpWebRequest.GetResponse;
        // StreamReader := StreamReader.StreamReader(HttpWebResponse.GetResponseStream);
        // String := StreamReader.ReadToEnd();
        // MESSAGE('%1', String);
        //IF JSonMgt.ReadFirstJSonValue(String, 'status_code') = '1' THEN
    end;

    local procedure GetTotalGSTBaseAmt(DocumentNo: Code[20]; ItemNo: Code[20]) TotalAmt: Decimal
    var
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
    begin
        DetailedGSTLedgerEntry.SETRANGE("Document No.", DocumentNo);
        DetailedGSTLedgerEntry.SETRANGE("No.", ItemNo);
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                TotalAmt += DetailedGSTLedgerEntry."GST Base Amount";
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        EXIT(ABS(TotalAmt));
    end;


    procedure AutoGetGSTNoInfo(GSTNo: Code[20]): Boolean
    begin
        JSonMgt.CreateWebRequestForGSTNo(HttpWebRequest, 'https://taxpayer.irisgst.com/api/search?gstin=' + GSTNo, 'GET');
        //HttpWebResponse := HttpWebRequest.GetResponse;
        // StreamReader := StreamReader.StreamReader(HttpWebResponse.GetResponseStream);
        HttpWebResponse.Content.ReadAs(RequestText);
        //RequestText := StreamReader.ReadToEnd();
        IF JSonMgt.ReadFirstJSonValue(RequestText, 'status_code') = '1' THEN
            EXIT(TRUE)
        ELSE
            ERROR('Please manually verify GSTIN again!!');
    end;


    procedure GetGSTDistance(SaleInvHeader: Record 112)
    var
        SalesInvoiceHeader: Record 112;
        DistanceKM: Text;
    begin
        SaleInvHeader.TESTFIELD("Bill-to Post Code");
        SaleInvHeader.TESTFIELD("Ship-to Post Code");
        IF Location.GET(SaleInvHeader."Location Code") THEN
            FromShiptoCode := Location."Post Code";
        // CLEAR(TempPostingExchField);
        // TempPostingExchField.DELETEALL;

        // JSonMgt.CreateWebRequest(HttpWebRequest, 'https://api.irisgst.com/irisgst/topaz/common/distance?fromPincode='
        // + FromShiptoCode + '&toPincode' + '=' + SaleInvHeader."Ship-to Post Code", 'GET');
        // HttpWebResponse := HttpWebRequest.GetResponse;
        // StreamReader := StreamReader.StreamReader(HttpWebResponse.GetResponseStream);
        // String := StreamReader.ReadToEnd();

        // MESSAGE('%1', String);
        // TempPostingExchField2.RESET;
        // TempPostingExchField2.SETRANGE("Node ID", 'response.distance_text');
        // IF TempPostingExchField2.FINDFIRST THEN BEGIN
        //     DistanceKM := DELCHR(TempPostingExchField2.Value, '=', ' km');
        //     EVALUATE(SaleInvHeader."Distance (Km)", DistanceKM);
        //     SaleInvHeader.MODIFY;
        // END;
    end;

    procedure PrintAnyDocument(ItemCode: Code[20])
    var
        Item: Record 27;
        RecordLink: Record 2000000068;
        RecordRef: RecordRef;
    begin
        IF Item.GET(ItemCode) THEN BEGIN
            RecordRef.GETTABLE(Item);
            RecordLink.RESET;
            RecordLink.SETRANGE(RecordLink."Record ID", RecordRef.RECORDID);
            IF RecordLink.FINDFIRST THEN BEGIN
                // IF NOT TryPrintAnyDocument(RecordLink.URL1) THEN
                //     ERROR('Not able to print %1. \\ERROR: %2', RecordLink.URL1, GETLASTERRORTEXT);
            END;
        END;
    end;


    // local procedure TryPrintAnyDocument(Path: Text)
    // var

    //     ProcessStartInfo: DotNet ProcessStartInfo;

    //     ProcessWindowStyle: DotNet ProcessWindowStyle;

    //     Process: DotNet Process;
    // begin
    //     ProcessStartInfo := ProcessStartInfo.ProcessStartInfo(Path);
    //     ProcessStartInfo.Verb := 'Print';
    //     ProcessStartInfo.CreateNoWindow := TRUE;
    //     ProcessStartInfo.WindowStyle := ProcessWindowStyle.Hidden;
    //     Process := Process.Process;
    //     Process.Start(ProcessStartInfo);
    // end;
}

