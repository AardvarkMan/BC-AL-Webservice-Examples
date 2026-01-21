codeunit 50001 "ARD_Validate Email"
{
    /// <summary>
    /// Sends an HTTP GET request to the Disify email-validation API for the given email address and returns whether the address is valid.
    /// </summary>
    /// <param name="EmailAddress">The email address to validate.</param>
    /// <returns>True if the API indicates the email is valid; otherwise False.</returns>
    /// <remarks>
    /// Calls https://www.disify.com/api/email/{EmailAddress} using HttpClient, sets request and content headers, reads the response content and delegates parsing to ParseValidation(Result).
    /// </remarks>
    /// <exception>
    /// Raises an error with message 'Web service call failed.' (wrapped in ErrorInfo) when the HTTP request is not successful.
    /// </exception>
    procedure SendRequest(EmailAddress: Text) ResponseText: Boolean
    var
        Client: HttpClient;
        HttpRequestMessage: HttpRequestMessage;
        RequestHeaders: HttpHeaders;
        RequestURI: Text;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        HttpMethod: Text[6];

        IsSuccessful: Boolean;
        ResponseMessage: HttpResponseMessage;
        ServiceCallErr: Label 'Web service call failed.';
        ErrorInfoObject: ErrorInfo;

        Result: Text;
    begin
        HttpMethod := 'GET';
        RequestURI := 'https://www.disify.com/api/email/' + EmailAddress;

        // This shows how you can set or change HTTP content headers in your request
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'multipart/form-data;boundary=boundary');

        // This shows how you can set HTTP request headers in your request
        HttpRequestMessage.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Accept', 'application/json');
        RequestHeaders.Add('Accept-Encoding', 'utf-8');
        RequestHeaders.Add('Connection', 'Keep-alive');

        HttpRequestMessage.SetRequestUri(RequestURI);
        HttpRequestMessage.Method(HttpMethod);

        IsSuccessful := Client.Send(HttpRequestMessage, ResponseMessage);

        if not IsSuccessful then begin
            ErrorInfoObject.DetailedMessage := 'Sorry, we could not retrieve the cat info right now.';
            ErrorInfoObject.Message := ServiceCallErr;
            Error(ErrorInfoObject);
        end;

        ResponseMessage.Content().ReadAs(Result);
        exit(ParseValidation(Result));
    end;

    procedure ParseValidation(ResponseText: Text): Boolean
    var
        JsonObject: JsonObject;
        format: Boolean;
        domain: Text;
        disposable: Boolean;
        dns: Boolean;
    begin
        JsonObject.ReadFrom(ResponseText);
        format := JsonObject.GetBoolean('format');
        domain := JsonObject.GetText('domain');
        disposable := JsonObject.GetBoolean('disposable');
        dns := JsonObject.GetBoolean('dns');
        
        if format and dns and not disposable then
            exit(true)
        else
            exit(false);

    end;
}
