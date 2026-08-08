codeunit 50011 "Json Mgt for E Way Bill"
{

    trigger OnRun()
    begin
    end;

    var
        //TempPostingExchField: Record 50061;
        // StringBuilder: DotNet StringBuilder;
        // StringWriter: DotNet StringWriter;
        EwaySetup: Record 50091;
        JsonObject1: JsonObject;
        JsonArray1: JsonArray;

        JsonObjectHeader: JsonObject;
        JsonArrayHeader: JsonArray;
        IsBoolean: Boolean;
    // JsonTextWriter: DotNet JsonTextWriter;
    // JsonTextReader: DotNet JsonTextReader;
    // ServicePointManager: DotNet ServicePointManager;
    // SecurityProtocolType: DotNet SecurityProtocolType;


    procedure Initialize()
    var

    begin
        Clear(JsonObjectHeader);
        Clear(JsonObject1);
        Clear(JsonArray1);
        IsBoolean := false;
    end;

    procedure StartJSon()
    var
        JsonObject: JsonObject;

    begin
        Clear(JsonObject1);
        IsBoolean := true;
    end;

    procedure StartJSonArray()
    var
        JsonArray: JsonArray;
    begin
        Clear(JsonArray1);
    end;

    procedure AddToJSon(VariableName: Text; Variable: Variant)
    var
        JsonObjectAdd: JsonObject;
    begin
        if IsBoolean then begin
            if JsonObject1.Contains(VariableName) then
                JsonObject1.Remove(VariableName);
            JsonObject1.Add(VariableName, FORMAT(Variable, 0, 9));
        end else begin
            if JsonObjectHeader.Contains(VariableName) then
                JsonObjectHeader.Remove(VariableName);
            JsonObjectHeader.Add(VariableName, FORMAT(Variable, 0, 9));
        end;

    end;

    procedure EndJSonArray()
    begin

    end;

    procedure EndJSon()
    begin
        if JsonObject1.Keys.Count > 0 then
            JsonArray1.Add(JsonObject1);
        Clear(JsonObject1);
        IsBoolean := false;
    end;

    procedure GetJSon() JSon: Text
    begin
        JsonObjectHeader.WriteTo(JSon);
        exit(JSon);
    end;


    // procedure ReadJSon(var String: text; var TempPostingExchField: Record 50385 temporary)
    // var
    //     // PrefixArray: DotNet Array;
    //     // PrefixString: DotNet String;

    //     JsonObject: JsonObject;
    //     JsonArray: JsonArray;
    //     PropertyName: Text;
    //     ColumnNo: Integer;
    //     InArray: array[250] of Boolean;
    //     JsonToken: JsonToken;
    //     JsonManagement: Codeunit "JSON Management";
    //     ArrayJsonMgt: Codeunit "JSON Management";
    //     ObjectJsonMgt: Codeunit "JSON Management";
    //     LineNo: Integer;
    //     DataExchNo: Integer;
    //     TempJsonObject: Text;
    //     EntryNo: Integer;
    // // JsonToken: DotNet JsonToken;
    // // StringReader: DotNet StringReader;
    // begin
    //     JsonManagement.InitializeObject(String);
    //     if JsonManagement.GetArrayPropertyValueAsStringByName('TempPostingExchField', TempJsonObject) then begin
    //         ObjectJsonMgt.InitializeObject(TempJsonObject);

    //         TempPostingExchField.Init();
    //         ObjectJsonMgt.GetStringPropertyValueByName('Data Exch. No.', PropertyName);
    //         Evaluate(DataExchNo, PropertyName);
    //         TempPostingExchField.Validate("Data Exch. No.", DataExchNo);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Line No.', PropertyName);
    //         Evaluate(LineNo, PropertyName);
    //         TempPostingExchField.Validate("Line No.", LineNo);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Column No.', PropertyName);
    //         Evaluate(ColumnNo, PropertyName);
    //         TempPostingExchField.Validate("Column No.", ColumnNo);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Node ID', PropertyName);
    //         TempPostingExchField.Validate("Node ID", PropertyName);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Entry No.', PropertyName);
    //         Evaluate(EntryNo, PropertyName);
    //         TempPostingExchField."Entry No." := EntryNo + 1;
    //         TempPostingExchField.Insert();

    //         ArrayJsonMgt.InitializeCollection(TempJsonObject);




    //         // PrefixArray := PrefixArray.CreateInstance(GETDOTNETTYPE(String), 1250);
    //         // StringReader := StringReader.StringReader(String); //moved from global to local
    //         // JsonTextReader := JsonTextReader.JsonTextReader(StringReader);
    //         // WHILE JsonTextReader.Read DO
    //         //     CASE TRUE OF
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.StartObject) = 0:
    //         //             ;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.StartArray) = 0:
    //         //             BEGIN
    //         //                 InArray[JsonTextReader.Depth + 1] := TRUE;
    //         //                 ColumnNo := 0;
    //         //             END;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.StartConstructor) = 0:
    //         //             ;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.PropertyName) = 0:
    //         //             BEGIN
    //         //                 PrefixArray.SetValue(JsonTextReader.Value, JsonTextReader.Depth - 1);
    //         //                 IF JsonTextReader.Depth > 1 THEN BEGIN
    //         //                     PrefixString := PrefixString.Join('.', PrefixArray, 0, JsonTextReader.Depth - 1);
    //         //                     IF PrefixString.Length > 0 THEN
    //         //                         PropertyName := PrefixString.ToString + '.' + FORMAT(JsonTextReader.Value, 0, 9)
    //         //                     ELSE
    //         //                         PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //         //                 END ELSE
    //         //                     PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //         //             END;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.String) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Integer) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Float) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Boolean) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Date) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Bytes) = 0:
    //         //             BEGIN
    //         //                 //IF NOT TempPostingExchField.GET(JsonTextReader.Depth,JsonTextReader.LineNumber,ColumnNo,PropertyName) THEN BEGIN
    //         //                 TempPostingExchField.INIT;
    //         //                 TempPostingExchField."Data Exch. No." := JsonTextReader.Depth;
    //         //                 TempPostingExchField."Line No." := JsonTextReader.LineNumber;
    //         //                 TempPostingExchField."Column No." := ColumnNo;
    //         //                 TempPostingExchField."Node ID" := PropertyName;
    //         //                 TempPostingExchField."Line Position" := JsonTextReader.LinePosition;
    //         //                 //MESSAGE('PropertyName = %1\\Value = %2',PropertyName,FORMAT(JsonTextReader.Value,0,9));
    //         //                 TempPostingExchField.Value := COPYSTR(FORMAT(JsonTextReader.Value, 0, 9), 1, 250);
    //         //                 TempPostingExchField."Data Exch. Line Def Code" := JsonTextReader.TokenType.ToString;
    //         //                 TempPostingExchField."Entry No." := TempPostingExchField."Entry No." + 1;
    //         //                 TempPostingExchField.INSERT;
    //         //                 //END;
    //         //             END;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.EndConstructor) = 0:
    //         //             ;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.EndArray) = 0:
    //         //             InArray[JsonTextReader.Depth + 1] := FALSE;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.EndObject) = 0:
    //         //             IF JsonTextReader.Depth > 0 THEN
    //         //                 IF InArray[JsonTextReader.Depth] THEN ColumnNo += 1;
    //         //     END;
    //     end;
    // end;


    procedure ReadFirstJSonValue(var JsonText: text; ParameterName: Text) ParameterValue: Text
    var
        PropertyName: Text;

        JsonToken: JsonToken;
        JsonObjectFirst: JsonObject;
        JsonValue: JsonValue;
        AccessToken: text;
        ResponseObj: JsonObject;

    begin
        if JsonText = '' then
            Error('Json is Empty');

        if not JsonObjectFirst.ReadFrom(JsonText) then
            Error('Invalid JSON');

        if JsonObjectFirst.Get('response', JsonToken) then begin
            ResponseObj := JsonToken.AsObject();

            if ResponseObj.Get(ParameterName, JsonToken) then begin
                JsonValue := JsonToken.AsValue();
                exit(JsonValue.AsText());
            end;
        end;

        exit('');

    end;


    procedure DownloadString(Url: Text; UserName: Text; Password: Text): Text
    var
        WebClient: HttpClient;
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Headers: HttpHeaders;
        AuthText: Text;
        AuthBase64: Text;
        ResponseText: Text;
    // WebClient: DotNet WebClient;
    // Credential: DotNet NetworkCredential;
    begin

        Request.SetRequestUri(Url);
        Request.Method := 'GET';

        AuthText := UserName + ':' + Password;
        //AuthBase64 := ToBase64.ConvertToBase64(AuthText);

        Request.GetHeaders(Headers);
        Headers.Add('Authorization', 'Basic ' + AuthText);

        Client.Send(Request, Response);
        if not Response.IsSuccessStatusCode() then
            Error('HTTP Error %1', Response.HttpStatusCode());

        Response.Content().ReadAs(ResponseText);
        exit(ResponseText);


        // Credential := Credential.NetworkCredential;
        // Credential.UserName := UserName;
        // Credential.Password := Password;

        // WebClient := WebClient.WebClient;
        // WebClient.Credentials := Credential;
        // EXIT(WebClient.DownloadString(Url));
    end;


    procedure CreateWebRequest(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var
        Headers: HttpHeaders;
    // ServicePointManager: DotNet ServicePointManager;
    // SecurityProtocolType: DotNet SecurityProtocolType;
    begin
        // EwaySetup.GET;

        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method(Method);

        HttpWebRequest.GetHeaders(Headers);
        Headers.Add('Accept', 'application/json');
        Headers.Add('Content-Type', 'application/json');

        // Headers.Add('x-auth-token', EwaySetup.Password1 + EwaySetup.Password2);
        Headers.Add('companyid', EwaySetup."Company ID");
        Headers.Add('product', 'TOPAZ');

        //Himanshu 161225

        // ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls12;
        // HttpWebRequest.UseDefaultCredentials := TRUE;
        // HttpWebRequest.Method := Method;
        // HttpWebRequest.KeepAlive := TRUE;
        // HttpWebRequest.Timeout := 50000;
        // HttpWebRequest.ContentType('application/json');
        // HttpWebRequest.Headers.Add('x-auth-token:' + EwaySetup.Password1 + EwaySetup.Password2);
        // HttpWebRequest.Headers.Add('companyid:' + EwaySetup."Company ID");
        // HttpWebRequest.Headers.Add('product: TOPAZ');
    end;


    procedure CreateCredentials(var HttpWebRequest: HttpRequestMessage; UserName: Text; Password: Text)
    var
        Headers: HttpHeaders;
        AuthText: Text;
        AuthBase64: Text;
    //Credential: DotNet NetworkCredential;
    begin
        AuthText := UserName + ':' + Password;
        //AuthBase64 := Base64.ConvertToBase64(AuthText);

        HttpWebRequest.GetHeaders(Headers);
        Headers.Add('Authorization', 'Basic ' + AuthText);



        //Himanshu 161225
        // Credential := Credential.NetworkCredential;
        // Credential.UserName := UserName;
        // Credential.Password := Password;
        // HttpWebRequest.Credentials := Credential;
    end;


    procedure SetRequestStream(var HttpWebRequest: HttpRequestMessage; var RequestText: Text)
    var
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
    begin
        Content.WriteFrom(RequestText);
        Content.GetHeaders(ContentHeaders);
        ContentHeaders.Clear();
        ContentHeaders.Add('Content-Type', 'application/json');
        HttpWebRequest.Content := Content;
    end;


    procedure DoWebRequest(var HttpWebRequest: HttpRequestMessage; var HttpWebResponse: HttpResponseMessage; IgnoreCode: Code[10])
    var

        Client: HttpClient;
    begin
        if not Client.Send(HttpWebRequest, HttpWebResponse) then
            Error('Request failed');
    end;

    procedure GetResponseStream(var HttpWebResponse: HttpResponseMessage; var ResponseText: Text)
    var
    begin

        HttpWebResponse.Content.ReadAs(ResponseText);
        if not HttpWebResponse.IsSuccessStatusCode() then
            Error('Error: %1 %2', HttpWebResponse.HttpStatusCode, ResponseText);
    end;

    // procedure GetValueFromJsonString(var JsonText: Text; ParameterName: Text): Text
    // var
    //     JsonObj: JsonObject;
    //     JsonToken: JsonToken;
    //     TempPostingExchField: Record 50385;
    // begin
    //     ReadJSon(JsonText, TempPostingExchField);
    //     EXIT(GetJsonValue(TempPostingExchField, ParameterName));
    // end;

    //Himanshu 251225

    // procedure GetJsonValue(var TempPostingExchField: Record 50385 temporary; ParameterName: Text): Text
    // begin
    //     TempPostingExchField.Reset();
    //     TempPostingExchField.SETRANGE("Node ID", ParameterName);
    //     if TempPostingExchField.FindFirst() then
    //         exit(TempPostingExchField.Value);


    //     // WITH TempPostingExchField DO BEGIN
    //     //     SETRANGE("Node ID", ParameterName);
    //     //     IF FINDFIRST THEN EXIT(Value);
    //     // END;
    // end;


    // procedure AddDecToJSon(VariableName: Text; Variable: Variant)
    // begin
    //     JsonTextWriter.WritePropertyName(VariableName);
    //     JsonTextWriter.WriteValue(Variable);
    // end;


    // procedure AddNullToJSon(VariableName: Text)
    // begin
    //     JsonTextWriter.WritePropertyName(VariableName);
    //     JsonTextWriter.WriteRawValue('null');
    // end;


    procedure CreateWebRequest2(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var
        Headers: HttpHeaders;
    begin
        EwaySetup.GET;
        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method := Method;
        HttpWebRequest.GetHeaders(Headers);
        //Headers.Clear();
        // Headers.Add('Content-Type', 'application/json');
        Headers.Add('companyid', EwaySetup."Company ID");
        // ////Headers.Add('x-auth-token', EInvoiceSetup."E-Password1" + EInvoiceSetup."E-Password2");
        Headers.Add('x-auth-token', EwaySetup."Auth Token");
        Headers.Add('product', 'TOPAZ');

    end;


    procedure UploadJSon2(WebServiceURL: Text; var RequestText: Text; Method: Text)
    var
        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        ResponseText: Text;
    begin

        CreateWebRequest2(HttpWebRequest, WebServiceURL, Method);
        SetRequestStream(HttpWebRequest, RequestText);
        DoWebRequest(HttpWebRequest, HttpWebResponse, '');
        GetResponseStream(HttpWebResponse, ResponseText);
        RequestText := ResponseText;
    end;


    procedure UploadJSon(WebServiceURL: Text; var RequestText: Text; Method: Text)
    var
        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        ResponseText: Text;
    begin
        EwaySetup.GET;
        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method := Method;
        HttpWebRequest.GetHeaders(Headers);
        //Headers.Clear();

        // Headers.Add('Content-Type', 'application/json');
        Headers.Add('companyid', EwaySetup."Company ID");
        //Headers.Add('x-auth-token', EwaySetup."E-Password1" + EwaySetup."E-Password2");
        Headers.Add('x-auth-token', EwaySetup."Auth Token");
        Headers.Add('product', 'TOPAZ');


        //GET POST
        Content.WriteFrom(ResponseText);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');
        HttpWebRequest.Content := Content;


        if not Client.Send(HttpWebRequest, HttpWebResponse) then
            Error('Web failed.');

        HttpWebResponse.Content.ReadAs(ResponseText);
        if not HttpWebResponse.IsSuccessStatusCode() then
            Error('Error: %1 %2', HttpWebResponse.HttpStatusCode, ResponseText);
        RequestText := ResponseText;

        // CreateWebRequest(HttpWebRequest, WebServiceURL, Method);
        // SetRequestStream(HttpWebRequest, String);
        // DoWebRequest(HttpWebRequest, HttpWebResponse, '');
        // GetResponseStream(HttpWebResponse, String);
    end;


    // procedure ReadJSon2(var String: Text; var TempPostingExchField: Record 50385 temporary)
    // var
    //     PrefixArray: DotNet Array;
    //     PrefixString: DotNet String;
    //     PropertyName: Text;
    //     ColumnNo: Integer;
    //     InArray: array[250] of Boolean;
    //     JsonToken: DotNet JsonToken;
    //     StringReader: DotNet StringReader;
    // begin
    //     PrefixArray := PrefixArray.CreateInstance(GETDOTNETTYPE(String), 1250);
    //     StringReader := StringReader.StringReader(String); //moved from global to local
    //     JsonTextReader := JsonTextReader.JsonTextReader(StringReader);
    //     WHILE JsonTextReader.Read DO
    //         CASE TRUE OF
    //             JsonTextReader.TokenType.CompareTo(JsonToken.StartObject) = 0:
    //                 ;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.StartArray) = 0:
    //                 BEGIN
    //                     InArray[JsonTextReader.Depth + 1] := TRUE;
    //                     ColumnNo := 0;
    //                 END;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.StartConstructor) = 0:
    //                 ;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.PropertyName) = 0:
    //                 BEGIN
    //                     PrefixArray.SetValue(JsonTextReader.Value, JsonTextReader.Depth - 1);
    //                     IF JsonTextReader.Depth > 1 THEN BEGIN
    //                         PrefixString := PrefixString.Join('.', PrefixArray, 0, JsonTextReader.Depth - 1);
    //                         IF PrefixString.Length > 0 THEN
    //                             PropertyName := PrefixString.ToString + '.' + FORMAT(JsonTextReader.Value, 0, 9)
    //                         ELSE
    //                             PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //                     END ELSE
    //                         PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //                 END;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.String) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Integer) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Float) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Boolean) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Date) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Bytes) = 0:
    //                 BEGIN
    //                     TempPostingExchField."Data Exch. No." := JsonTextReader.Depth;
    //                     TempPostingExchField."Line No." := JsonTextReader.LineNumber;
    //                     TempPostingExchField."Column No." := ColumnNo;
    //                     TempPostingExchField."Node ID" := PropertyName;
    //                     TempPostingExchField.Value := FORMAT(JsonTextReader.Value, 0, 9);
    //                     TempPostingExchField."Data Exch. Line Def Code" := JsonTextReader.TokenType.ToString;
    //                     TempPostingExchField.INSERT;
    //                 END;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.EndConstructor) = 0:
    //                 ;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.EndArray) = 0:
    //                 InArray[JsonTextReader.Depth + 1] := FALSE;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.EndObject) = 0:
    //                 IF JsonTextReader.Depth > 0 THEN
    //                     IF InArray[JsonTextReader.Depth] THEN ColumnNo += 1;
    //         END;
    // end;


    procedure StartJsonArray2(BranchName: Text)
    var
        jsonArr: JsonArray;
    begin
        Clear(JsonArray1);

        if JsonObjectHeader.Contains(BranchName) then
            JsonObjectHeader.Remove(BranchName);

        JsonObjectHeader.Add(BranchName, JsonArray1);
        // JsonTextWriter.WritePropertyName(BranchName);
        // JsonTextWriter.WriteStartArray;
    end;

    // procedure WriteString(Input: Text)
    // begin
    //     StringWriter.Write(Input);
    // end;

    procedure AddJsonCurlyBracket(BranchName: Text)
    begin

        JsonObjectHeader.Add('BranchName', BranchName);
        // JsonTextWriter.WritePropertyName(BranchName);
        // StringWriter.Write('');
        // JsonTextWriter.WriteStartObject;
    end;


    procedure EndJSonCurlyBracket()
    var
        JsonText: Text;
    begin

        JsonObjectHeader.WriteTo(JsonText);
        Message(JsonText);
        // JsonTextWriter.WriteEndObject;
        // StringWriter.Write('');
    end;


    // procedure AddToJSonValue(Variable: Variant)
    // begin
    //     //JsonTextWriter.WritePropertyName;
    //     JsonTextWriter.WriteValue(FORMAT(Variable, 0, 9));
    // end;

    // procedure AddToJSonValueWithDoubleComm(Variable: Variant)
    // begin
    //     //JsonTextWriter.WritePropertyName;
    //     JsonTextWriter.WriteRawValue(FORMAT(Variable, 0, 9));
    // end;

    //himanshu 221225

    procedure AddToJSonRaw(VariableName: Text; Variable: Variant)
    jsonobj1: JsonObject;
    begin
        if Format(Variable) = '' then
            exit;

        if Format(Variable) = 'null' then
            exit;

        if IsBoolean then begin
            if JsonObject1.Contains(VariableName) then
                JsonObject1.Remove(VariableName);
            JsonObject1.Add(VariableName, FORMAT(Variable, 0, 9));
        end else begin
            if JsonObjectHeader.Contains(VariableName) then
                JsonObjectHeader.Remove(VariableName);
            JsonObjectHeader.Add(VariableName, FORMAT(Variable, 0, 9));
        end

        // JsonTextWriter.WritePropertyName(VariableName);
        // JsonTextWriter.WriteRawValue(FORMAT(Variable, 0, 9));
    end;



    procedure CreateWebRequestForGSTNo(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var

        ContentHeaders: HttpHeaders;
    // ServicePointManager: DotNet ServicePointManager;
    // SecurityProtocolType: DotNet SecurityProtocolType;
    begin
        // EwaySetup.GET;
        HttpWebRequest.SetRequestUri(WebServiceURL);

        HttpWebRequest.GetHeaders(ContentHeaders);

        HttpWebRequest.Method := Method;
        ContentHeaders.Add('Content-Type', 'application/json');
        ContentHeaders.Add('apikey', 'eccdfa79-adba-40ac-b9eb-e8fa2e678fc5');

        // ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls12;//TL12
        // HttpWebRequest.Method := Method;
        // HttpWebRequest.KeepAlive := TRUE;
        // HttpWebRequest.Timeout := 500000;
        // HttpWebRequest.ContentType('application/json');
        // HttpWebRequest.Headers.Add('apikey', 'eccdfa79-adba-40ac-b9eb-e8fa2e678fc5');
    end;
}

