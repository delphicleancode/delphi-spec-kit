unit Discount.Tests.Orders.Service;

interface

uses DUnitX.TestFramework, Discount.Application.Orders.Service;

type
  [TestFixture]
  TDiscountTests = class
  public
    [Test] procedure Calculate_Zero_ReturnsSubtotal;
    [Test] procedure Calculate_Maximum_ReturnsDiscountedTotal;
    [Test] procedure Save_AboveLimit_DoesNotWrite;
  end;

implementation

type
  TFakeWriter = class(TInterfacedObject, ITotalWriter)
  private
    FWrites: Integer;
  public
    /// <summary>Count calls without contacting a database.</summary>
    procedure Save(ATotal: Currency);
    property Writes: Integer read FWrites;
  end;

procedure TFakeWriter.Save(ATotal: Currency);
begin
  Inc(FWrites);
end;

procedure TDiscountTests.Calculate_Zero_ReturnsSubtotal;
var
  LService: TDiscountService;
begin
  LService := TDiscountService.Create(TFakeWriter.Create);
  try
    Assert.IsTrue(LService.Calculate(100, 0) = 100);
  finally
    LService.Free;
  end;
end;

procedure TDiscountTests.Calculate_Maximum_ReturnsDiscountedTotal;
var
  LService: TDiscountService;
begin
  LService := TDiscountService.Create(TFakeWriter.Create);
  try
    Assert.IsTrue(LService.Calculate(100, 10) = 90);
  finally
    LService.Free;
  end;
end;

procedure TDiscountTests.Save_AboveLimit_DoesNotWrite;
var
  LWriter: TFakeWriter;
  LService: TDiscountService;
begin
  LWriter := TFakeWriter.Create;
  LService := TDiscountService.Create(LWriter);
  try
    Assert.WillRaise(procedure begin LService.Save(100, 11); end, EInvalidDiscount);
    Assert.AreEqual(0, LWriter.Writes);
  finally
    LService.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TDiscountTests);
end.
