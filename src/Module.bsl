#Region Public

// Validate a normalized UPD net amount in a single currency, before tax.
//
// Parameters:
//  InvoiceRows - Array - Structures containing ItemCode, Quantity, UnitPrice and LineNet.
//  DeclaredNet - Number - Net amount stated in the document header.
//
// Returns:
//  Structure - IsValid flag, sum of submitted lines and issues with one-based row numbers.
Function CheckLines(Val InvoiceRows, Val DeclaredNet) Export
	Report = New Structure("Issues, NetSum, IsValid", New Array, 0, False);
	If InvoiceRows.Count() = 0 Then
		AddIssue(Report, 0, "EmptyDocument");
	EndIf;
	RowNumber = 0;
	For Each InvoiceRow In InvoiceRows Do
		RowNumber = RowNumber + 1;
		If IsBlankString(InvoiceRow.ItemCode) Then
			AddIssue(Report, RowNumber, "MissingCode");
		EndIf;
		If InvoiceRow.Quantity <= 0 Then
			AddIssue(Report, RowNumber, "InvalidQuantity");
		EndIf;
		If InvoiceRow.UnitPrice < 0 Then
			AddIssue(Report, RowNumber, "NegativePrice");
		EndIf;
		If Round(InvoiceRow.Quantity * InvoiceRow.UnitPrice, 2) <> InvoiceRow.LineNet Then
			AddIssue(Report, RowNumber, "LineMismatch");
		EndIf;
		Report.NetSum = Report.NetSum + InvoiceRow.LineNet;
	EndDo;
	If Report.NetSum <> DeclaredNet Then
		AddIssue(Report, 0, "TotalMismatch");
	EndIf;
	Report.IsValid = Report.Issues.Count() = 0;
	Return Report;
EndFunction

// Run the embedded examples. A failed assertion raises an exception.
//
// Returns:
//  Number - Number of successful assertions.
Function RunTests() Export
	InvoiceRows = New Array;
	Report = CheckLines(InvoiceRows, 0);
	Passed = CheckThat(Report.Issues[0].Reason = "EmptyDocument", "Empty document");
	InvoiceRows.Add(New Structure("ItemCode, Quantity, UnitPrice, LineNet", "BLUE-7", 3, 1.234, 3.70));
	InvoiceRows.Add(New Structure("ItemCode, Quantity, UnitPrice, LineNet", "GOLD-3", 2, 1.88, 3.76));
	Report = CheckLines(InvoiceRows, 7.46);
	Passed = Passed + CheckThat(Report.IsValid And Report.NetSum = 7.46, "Line rounding");
	Report = CheckLines(InvoiceRows, 7.45);
	Passed = Passed + CheckThat(Report.Issues[0].Reason = "TotalMismatch", "Header total");

	InvoiceRows[1].LineNet = 3.77;
	Report = CheckLines(InvoiceRows, 7.47);
	Passed = Passed + CheckThat(Report.Issues[0].Reason = "LineMismatch" And Report.Issues[0].RowNumber = 2,
		"Incorrect amount on line two");
	InvoiceRows[1].ItemCode = "";
	InvoiceRows[1].Quantity = 0;
	InvoiceRows[1].UnitPrice = -1;
	Report = CheckLines(InvoiceRows, 7.47);
	Passed = Passed + CheckThat(Not Report.IsValid And Report.Issues.Count() = 4, "Collect multiple issues");
	Passed = Passed + CheckThat(Report.Issues[1].Reason = "InvalidQuantity"
		And Report.Issues[2].Reason = "NegativePrice", "Price and quantity validation");
	Return Passed;
EndFunction

#EndRegion

#Region Private

Procedure AddIssue(Val Report, Val RowNumber, Val Reason)
	Report.Issues.Add(New Structure("RowNumber, Reason", RowNumber, Reason));
EndProcedure

Function CheckThat(Val IsCorrect, Val FailureMessage)
	If Not IsCorrect Then
		Raise FailureMessage;
	EndIf;
	Return 1;
EndFunction

#EndRegion
