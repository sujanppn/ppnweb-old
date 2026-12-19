(function (module) {
	module.controller('OrgCurrentBillCtrl', ['$scope', 'API', '$compile', '$location',
		function ($scope, API, $compile, $location) {

			var _orgId = 0;
			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = parseInt(localStorage._OrgId);
			}

			$scope.orgBill = null;

			var getOrgCurrentBill = function () {

				var model = {};
				model.OrganizationId = _orgId;
				model.DueBillOnly = '';
				model.PageNumber = '';
				model.PageSize = '';
				model.ShowAll = '';
				API.getWithParams("/License/GetOrgLicenseBill", model).then(function (data) {
					if (data.Data) {
						$scope.orgBill = data.Data;
						localStorage._TotalDueBalance = $scope.orgBill.TotalDueBalance;
					}
				});
			}
			getOrgCurrentBill();



			$scope.gotoBillingDetail = function () {
				$location.url('/billing');
			}

			$scope.payNow = function (amt) {
				if (amt) {
					$scope.$broadcast('openCreditCardSlider', { TotalAmount: amt });
				}
				else {
					$scope.$broadcast('openCreditCardSlider');
				}
			}

			$scope.downloadPdf = function () {
				var pdf = new jsPDF('p', 'pt', 'a4');
				//org-current-bill
				var html = $("#downloadInvoice").html();
				pdf.setFontSize(14);

				pdf.fromHTML(html, 100, 100, {
					'width': 400,
					'elementHandlers': {}
				});
				pdf.save('MyBill.pdf');

			}

			$scope.printBillingsInvoice = function () {
				window.print();
			}

			$scope.downloadCurrentBillingPdf = function () {
				var pdf = new jsPDF('l', 'pt', 'a4');

				//top header with light grey background
				pdf.setFillColor(232, 232, 232);
				pdf.rect(30, 60, 780, 60, 'F');


				//top header texts

				pdf.setFontType("normal");
				pdf.setFontSize(11);
				pdf.setTextColor(120, 117, 117);
				pdf.text("Invoice Date : " + moment.utc($scope.orgBill.InvoiceDate).format("MMM DD, YYYY"), 40, 80);

				pdf.setFontType("normal");
				pdf.setFontSize(11);
				pdf.setTextColor(120, 117, 117);
				pdf.text("Invoice Number : " + $scope.orgBill.InvoiceNumber, 40, 95);

				pdf.setFontType("normal");
				pdf.setFontSize(11);
				pdf.setTextColor(120, 117, 117);
				pdf.text("Account Holder : " + $scope.orgBill.OrganizationName, 40, 110);

				//Billing summary box header

				pdf.setFillColor(255, 140, 33);
				pdf.rect(30, 130, 200, 30, 'F');

				pdf.setFontType("bold");
				pdf.setFontSize(14);
				pdf.setTextColor(255, 255, 255);
				pdf.text("Billing Summary", 40, 150);

				//Item Description box header

				pdf.setFillColor(255, 140, 33);
				pdf.rect(240, 130, 380, 30, 'F');

				pdf.setFontType("bold");
				pdf.setFontSize(14);
				pdf.setTextColor(255, 255, 255);
				pdf.text("Item Description", 250, 150);

				//Amount box header

				pdf.setFillColor(255, 140, 33);
				pdf.rect(620, 130, 190, 30, 'F');

				pdf.setFontType("bold");
				pdf.setFontSize(14);
				pdf.setTextColor(255, 255, 255);
				pdf.text("Amount", 630, 150);

				//Billing summary box body

				pdf.setFillColor(232, 232, 232);
				pdf.rect(30, 170, 200, 260, 'F');

				// Item Description box body

				pdf.setFillColor(232, 232, 232);
				pdf.rect(240, 170, 380, 190, 'F');

				// Amount box body

				pdf.setFillColor(232, 232, 232);
				pdf.rect(620, 170, 190, 190, 'F');

				// total summary box body

				pdf.setDrawColor(232, 232, 232);
				pdf.rect(240, 370, 570, 60, 'S');

				// item description items seperator line

				pdf.setDrawColor(204, 204, 204);
				pdf.line(240, 255, 810, 255);


				//Billing summary items


				pdf.setFontType("bold");
				pdf.setFontSize(13);
				pdf.setTextColor(132, 119, 119);
				pdf.text("Billing Period", 40, 190);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text(moment.utc($scope.orgBill.BillFromDate).format("MMM DD, YYYY") + " - " + moment.utc($scope.orgBill.BillToDate).format("MMM DD, YYYY"), 40, 208);


				//item description body items



				pdf.setFontType("bold");
				pdf.setFontSize(13);
				pdf.setTextColor(132, 119, 119);
				pdf.text("Your Last Due Bill", 250, 190);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Previous balanced", 250, 208);

				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.PreviousBalance, 630, 208);


				pdf.setFontType("bold");
				pdf.setFontSize(13);
				pdf.setTextColor(132, 119, 119);
				pdf.text("Your Current Bill", 250, 275);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Monthly charges (" + $scope.orgBill.NumberOfPlayers + " players)", 250, 293);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.LicenseCharge, 630, 293);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Players activated (" + $scope.orgBill.ActivatedPlayers + ")", 250, 311);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.ActivationCharge, 630, 311);


				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Taxes", 250, 329);

				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.TotalVat, 630, 329);


				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Total current charges", 250, 347);

				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.CurrentBalance, 630, 347);

				//total summary


				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Adjustments", 250, 390);

				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.AdvanceAmount, 630, 390);


				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Total balance", 250, 405);

				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("$ " + $scope.orgBill.TotalDueBalance, 630, 405);



				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Total balance due by", 250, 420);

				pdf.setFontType("bold");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text(moment.utc($scope.orgBill.DueDate).format("MMM DD, YYYY"), 630, 420);



				// powered by PPN

				var pLogo = globalImg.ppn64BaseLogo;
				//powered by
				pdf.setFontType("normal");
				pdf.setFontSize(12);
				pdf.setTextColor(100, 100, 100);
				pdf.text("Powered by : : Peak Performance Network", 530, 530);

				pdf.addImage(pLogo, 'JPEG', 765, 508, 40, 40);





				pdf.save('MyBill.pdf');

			}

			global.sliderResize();

		}]);
})(angular.module('AdminCoachModuleSPA'));