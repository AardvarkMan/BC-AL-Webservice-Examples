pageextension 50000 "ARD_Customer Card" extends "Customer Card"
{
    layout
    {
        modify("E-Mail")
        {
            trigger OnBeforeValidate()
            var
                ARDValidateEmailCodeunit: Codeunit "ARD_Validate Email";
                IsValidEmail: Boolean;
            begin
                IsValidEmail := ARDValidateEmailCodeunit.SendRequest(Rec."E-Mail");
                if not IsValidEmail then
                    Error('The email address %1 is not valid.', Rec."E-Mail");
            end;
        }
    }

trigger OnOpenPage()
var
    ChuckNorrisJokeCodeunit: Codeunit "ARD_Get Chuck Norris Joke";
    ResponseText: Text;
begin
    ResponseText := ChuckNorrisJokeCodeunit.SendRequest();
    Message(ResponseText);
end;
}
