unit Discount.Application.Orders.Service;

interface

uses System.SysUtils;

type
  EInvalidDiscount = class(Exception);

  /// <summary>Accept the final total after validation.</summary>
  ITotalWriter = interface
    /// <summary>Record the discounted amount once.</summary>
    procedure Save(ATotal: Currency);
  end;

  TDiscountService = class
  private
    FWriter: ITotalWriter;
  public
    /// <summary>Bind the writer for this service instance.</summary>
    constructor Create(const AWriter: ITotalWriter);
    /// <summary>Apply a whole percentage between zero and ten.</summary>
    /// <exception cref="EInvalidDiscount">The percentage is outside the allowed range.</exception>
    function Calculate(ASubtotal: Currency; APercent: Integer): Currency;
    /// <summary>Validate the discount before calling the writer.</summary>
    procedure Save(ASubtotal: Currency; APercent: Integer);
  end;

implementation

constructor TDiscountService.Create(const AWriter: ITotalWriter);
begin
  inherited Create;
  if not Assigned(AWriter) then raise EArgumentNilException.Create('AWriter');
  FWriter := AWriter;
end;

function TDiscountService.Calculate(ASubtotal: Currency; APercent: Integer): Currency;
const
  MaxPercent = 10;
begin
  if (APercent < 0) or (APercent > MaxPercent) then
    raise EInvalidDiscount.Create('Discount must be between 0 and 10 percent');
  Result := ASubtotal - ASubtotal * APercent / 100;
end;

procedure TDiscountService.Save(ASubtotal: Currency; APercent: Integer);
begin
  FWriter.Save(Calculate(ASubtotal, APercent));
end;

end.
