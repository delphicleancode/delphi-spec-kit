# Technical plan

Keep the existing Currency subtotal. Add an integer percentage to Calculate and Save on TDiscountService. Calculate rejects values outside 0..10 with EInvalidDiscount. Save calls Calculate before ITotalWriter.Save. The caller owns the service, which holds a reference-counted writer.

Build DiscountTests.dpr for Win32. Use a local fake to count attempted writes. The UI and database schema remain unchanged.
