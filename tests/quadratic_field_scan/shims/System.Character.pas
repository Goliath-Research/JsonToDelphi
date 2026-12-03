unit System.Character;

{ Test shim. The product calls Char helpers from System.Character.
  The predicates delegate to the Free Pascal Character unit. }

{$mode delphi}
{$modeswitch typehelpers}

interface

type
  TCharHelper = type helper for Char
    function IsLetter: Boolean;
    function IsLetterOrDigit: Boolean;
  end;

implementation

uses
  Character;

function TCharHelper.IsLetter: Boolean;
begin
  Result := TCharacter.IsLetter(UnicodeChar(Self));
end;

function TCharHelper.IsLetterOrDigit: Boolean;
begin
  Result := TCharacter.IsLetterOrDigit(UnicodeChar(Self));
end;

end.
