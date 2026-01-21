codeunit 50000 "ARD_Get Chuck Norris Joke"
{
    /// <summary>
    /// Sends an HTTP GET request to the Chuck Norris jokes API (https://api.chucknorris.io/jokes/random),
    /// adjusts request and content headers, reads the response content and returns the parsed joke text.
    /// </summary>
    /// <returns>Parsed joke as Text.</returns>
    /// <remarks>
    /// - Configures request headers: Accept = "application/json", Accept-Encoding = "utf-8", Connection = "Keep-alive".
    /// - Ensures content headers do not contain an existing "Content-Type" and adds "multipart/form-data;boundary=boundary".
    /// - Executes the HTTP GET and reads response content, then delegates parsing to ParseJoke.
    /// </remarks>
    /// <exception cref="Error">Raised when the HTTP request fails. ErrorInfo contains a user-facing message and detailed information.</exception>
    procedure SendRequest() ResponseText: Text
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
        RequestURI := 'https://api.chucknorris.io/jokes/random';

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
        exit(ParseJoke(Result));
    end;

    procedure ParseJoke(ResponseText: Text): Text
    var
        JsonObject: JsonObject;
        JokeText: Text;
    begin
        JsonObject.ReadFrom(ResponseText);
        JokeText := JsonObject.GetText('value');
        exit(JokeText);
    end;
}
