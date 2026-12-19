
(function (module) {

    module.controller('PlayerBillingCtrl', ['$scope', 'API', '$compile', '$location', '$templateCache', '$route',
    function ($scope, API, $compile, $location, $templateCache, $route) {

        document.title = 'Billing & Payments';
        var _userId = 0;
        if (localStorage._UserId) {
            _userId = localStorage._UserId;
        }

        $scope.playerBillingList = [];
        $scope.playerBill = null;

        $scope.isInvoiceTab = true;
        $scope.isPaymentTab = false;

        $scope.filterOptions = {};

        $scope._invoiceTab = function () {
            $scope.filterOptions = {};
            try { $scope.invoicesGrid.dataSource.read(); } catch (ex) { }
            $scope.isInvoiceTab = true;
            $scope.isPaymentTab = false;
        }

        $scope._paymentTab = function () {
            $scope.filterOptions = {};
            try { $scope.paymentGrid.dataSource.read(); } catch (ex) { }
            $scope.isInvoiceTab = false;
            $scope.isPaymentTab = true;
        }

        var getOrgCurrentBill = function () {
            API.get("/License/GetPlayerCurrentBill/").then(function (data) {
                if (data.Data) {
                    $scope.playerBill = data.Data;
                }
            });
        }
        getOrgCurrentBill();

        $scope.pastDueBillDetail = [];
        $scope.currentDueBillDetail = [];
        $scope.showPastDueBillDetail = function (dueAmount) {
            if (!dueAmount || dueAmount === '0') {
                return;
            }
            API.get('/License/GetPastDueBillDetail/0/' + _userId).then(function (data) {
                if (data.Data) {
                    $scope.pastDueBillDetail = data.Data;
                    global.slideModalShow('#playerPastDueBillDetailSlider', '.page-header', 'F');
                }
                else {
                    $scope.pastDueBillDetail = [];
                }
            });
        };

        $scope.showCurrentDueBillDetail = function (dueAmount) {
            if (!dueAmount || dueAmount === '0') {
                return;
            }
            else {
                API.get('/License/GetCurrentDueBillDetail/0/' + _userId).then(function (data) {
                    if (data.Data) {
                        $scope.currentDueBillDetail = data.Data;
                        global.slideModalShow('#playerCurrentDueBillDetailSlider', '.page-header', 'F');
                    }
                    else {
                        $scope.currentDueBillDetail = [];
                    }
                });

            }
        }

        //Invoices grid options
        $scope._lstOfInvoiceDetails = [];

        $scope.invoicesGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["Invoice"] || [];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords || 0;
                    }
                },
                transport: {
                    read: function (e) {

                        var filterOptions = {
                            ToDate: $scope.filterOptions.ToDate,
                            FromDate: $scope.filterOptions.FromDate,
                            OrganizationId: 0,
                            BillState: '',
                            Page: e.data.page,
                            PageSize: e.data.pageSize,
                            ShowAll: 0,
                            Field: '',
                            Dir: '',
                        };

                        API.getWithParams('/License/PPNBillInvoiceGetList', filterOptions).then(function (data) {

                            if (data !== undefined && data !== null) {
                                $scope.playerBillingList = data.Data;
                                e.success(data["Data"]);
                            }
                            else {
                                $scope.playerBillingList = [];
                                e.success([{ Invoice: [], Pagination: { TotalRecords: 0 } }]);
                            }

                        }, function (err) {
                            console.log(err);
                            e.success([{ Invoice: [], Pagination: { TotalRecords: 0 } }]);
                        });
                    }
                },
                pageSize: 10,
                serverPaging: true,
                serverSorting: false
            },
            rowTemplate: kendo.template($("#invoicesGridRowTemplate").html()),
            sortable: true,
            noRecords: true,
            messages: {
                noRecords: "No invoices"
            },
            pageable: {
                pageSize: 10,
                pageSizes: [10, 25, 50],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },

            columns: [
                {
                    title: "Bill Type",
                    field: "BillType",
                    width: 120
                },
                {
                    title: "Invoice Date",
                    field: "InvoiceDate",
                    width: 120
                }, {
                    title: "Bill Number",
                    field: "InvoiceNumber",
                    width: 100
                }, {
                    title: "Amount ($)",
                    field: "TotalAmount",
                    width: 100
                }, {
                    title: "Due Date",
                    field: "DueDate",
                    width: 120
                }, {
                    title: "Bill Status",
                    field: "BillState",
                    width: 120
                }, {
                    title: "Payment Date",
                    field: "PaidDate",
                    width: 120
                }, {
                    title: "License Type",
                    field: "LicenseTypeName",
                    width: 150
                },
                 {
                     title: "Remarks",
                     field: "Remarks",
                     width: 180
                 }
            ]
        };

        $scope._selectedBillItem = {};
        $scope._getInvoiceDetails = function (item) {
            $scope._selectedBillItem = item;
            API.get('/License/PPNBillInvoiceGetDetail/' + item.InvoiceNumber).then(function (data) {
                $scope._lstOfInvoiceDetails = data.Data;
                global.slideModalShow('#invoiceDetailsSlider', '.page-header', 'F');
            });
        };

        $scope.invoiceDetailsSliderCloseBtn = function () {
            global.slideModalShow('#invoiceDetailsSlider', '.page-header', 'F');
            $('#invoiceDetailsSlider.popupSlide').attr('size', '');
        };

        $scope.invoiceDetailsSliderCompExp = function () {
            global.slideModalMinMax('#invoiceDetailsSlider', '.page-header', 'F');
        };

        $scope.playerPastDueBillDetailSliderCloseBtn = function () {
            global.slideModalShow('#playerPastDueBillDetailSlider', '.page-header', 'F');
            $('#playerPastDueBillDetailSlider.popupSlide').attr('size', '');
        };

        $scope.playerPastDueBillDetailSliderCompExp = function () {
            global.slideModalMinMax('#playerPastDueBillDetailSlider', '.page-header', 'F');
        };

        $scope.playerCurrentDueBillDetailSliderCloseBtn = function () {
            global.slideModalShow('#playerCurrentDueBillDetailSlider', '.page-header', 'F');
            $('#playerCurrentDueBillDetailSlider.popupSlide').attr('size', '');
        };

        $scope.playerCurrentDueBillDetailSliderCompExp = function () {
            global.slideModalMinMax('#playerCurrentDueBillDetailSlider', '.page-header', 'F');
        };

        //Payment Grid 
        $scope._lstOfPaymentDetails = [];

        $scope.paymentGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["BillPayment"] || [];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords || 0;
                    }
                },
                transport: {
                    read: function (e) {

                        var filterOptions = {
                            FromDate: $scope.filterOptions.FromDate,
                            ToDate: $scope.filterOptions.ToDate,
                            OrganizationId: 0,
                            Page: e.data.page,
                            PageSize: e.data.pageSize,
                            ShowAll: 0,
                            Field: '',
                            Dir: '',
                        };

                        API.getWithParams('/License/BillPaymentGetList', filterOptions).then(function (data) {

                            if (data !== undefined && data !== null) {
                                $scope.playerBillingList = data.Data;
                                e.success(data["Data"]);
                            }
                            else {
                                $scope.playerBillingList = [];
                                e.success([{ BillPayment: [], Pagination: { TotalRecords: 0 } }]);
                            }

                        }, function (err) {
                            console.log(err);
                            $scope.playerBillingList = [];
                            e.success([{ BillPayment: [], Pagination: { TotalRecords: 0 } }]);
                        });
                    }
                },
                pageSize: 10,
                serverPaging: true,
                serverSorting: false
            },
            rowTemplate: kendo.template($("#paymentGridRowTemplate").html()),
            sortable: true,
            noRecords: true,
            messages: {
                noRecords: "No payments"
            },
            pageable: {
                pageSize: 10,
                pageSizes: [10, 25, 50],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },
            columns: [
                {
                    title: "Invoice Number",
                    field: "BillPaymentId",
                    width: 100
                }, {
                    title: "Payment Date",
                    field: "PaidDate",
                    width: 120
                }, {
                    title: "Paid Amount ($)",
                    field: "TotalAmount",
                    width: 120
                }, {
                    title: "Payment Method",
                    field: "PaymentMethod",
                    width: 120
                }, {
                    title: "Card Type",
                    field: "CardType",
                    width: 120
                }, {
                    title: "Credit Card",
                    field: "MaskedCreditCardNumber",
                    width: 120
                }, {
                    title: "Authorization Code",
                    field: "AuthorizationCode",
                    width: 180
                }, {
                    title: "Payment Status",
                    field: "PaymentStatusName",
                    width: 120
                }, {
                    title: "Remarks",
                    field: "Remarks",
                    width: 180
                }
            ]
        };


        $scope._reloadGrid = function () {

            if ($scope.isInvoiceTab) {
                try { $scope.invoicesGrid.dataSource.read(); } catch (ex) { console.log(e); }
            }

            if ($scope.isPaymentTab) {
                try { $scope.paymentGrid.dataSource.read(); } catch (ex) { console.log(e); }
            }
        };

        $scope._selectedPaymentItem = {};
        $scope._getPaymentDetails = function (item) {
            $scope._selectedPaymentItem = item;
            API.get('/License/BillPaymentGetDetail/' + item.BillPaymentId).then(function (data) {
                $scope._lstOfPaymentDetails = data.Data;
                global.slideModalShow('#PaymentDetailsSlider', '.page-header', 'F');
            });
        };

        $scope.PaymentDetailsSliderCloseBtn = function () {
            global.slideModalShow('#PaymentDetailsSlider', '.page-header', 'F');
            $('#PaymentDetailsSlider.popupSlide').attr('size', '');
        };

        $scope.PaymentDetailsSliderCompExp = function () {
            global.slideModalMinMax('#PaymentDetailsSlider', '.page-header', 'F');
        };

        $scope.invoiceDetailPrint = function () {
            window.print();
        };

        $scope.downloadInvoicePdf = function () {
            var pdf = new jsPDF('l', 'pt', 'a4');

            //top header with light grey background
            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 60, 780, 50, 'F');


            //top header texts

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Date : " + moment.utc($scope._selectedBillItem.InvoiceDate).format("MMM DD, YYYY"), 40, 80);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Number : " + $scope._selectedBillItem.InvoiceNumber, 40, 95);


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
            pdf.rect(30, 170, 200, 250, 'F');

            // Item Description box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(240, 170, 380, 190, 'F');

            // Amount box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(620, 170, 190, 190, 'F');

            // total summary box body

            pdf.setDrawColor(232, 232, 232);
            pdf.rect(240, 370, 570, 50, 'S');


            //Billing summary items

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Bill Type", 40, 190);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope._selectedBillItem.BillType, 40, 208);

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("License Type", 40, 235);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope._selectedBillItem.LicenseTypeName, 40, 253);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(100, 100, 100);
            pdf.text("(" + $scope._selectedBillItem.LicenseSubTypeName + ")", 40, 268);


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Remarks", 40, 295);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope._selectedBillItem.Remarks, 40, 313);


            if ($scope._selectedBillItem.PaymentDate) {
                $scope.paymentDatePdf = moment.utc($scope._selectedBillItem.PaidDate).format("MMM DD, YYYY");
            } else {
                $scope.paymentDatePdf = "Not paid";
            }


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Payment Date", 40, 340);


            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope.paymentDatePdf, 40, 358);

            //item description body items

            //pdf.rect(240, 220, 380, 100, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Bill Payments", 250, 190);

            var itemYCord = 210;


            $.each($scope._lstOfInvoiceDetails, function (i, val) {
                var pdfQnt = val.Quantity
                if (pdfQnt > 0) {
                    pdfQnt = "(" + pdfQnt + ")";
                }
                else {
                    pdfQnt = '';
                }
                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text(val.ItemName + ' ' + pdfQnt + ' ', 250, itemYCord);

                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text("$ " + val.TotalAmt.toString(), 630, itemYCord);

                //console.log(val.ItemName);

                itemYCord += 15;
            })

            //total summary

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Total Amount", 250, 390);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope._selectedBillItem.TotalAmount, 630, 390);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Due Date", 250, 408);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope._selectedBillItem.DueDate).format("MMM DD, YYYY"), 630, 408);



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


        $scope.downloadPaymentPdf = function () {
            var pdf = new jsPDF('l', 'pt', 'a4');

            //top header with light grey background
            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 60, 780, 50, 'F');


            //top header texts

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            //$scope.printPdfDate = moment.utc($scope._selectedPaymentItem.PaidDate).format("MMM DD, YYYY");

            pdf.text("Payment Date : " + moment.utc($scope._selectedPaymentItem.PaidDate).format("MMM DD, YYYY"), 40, 80);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Paid By : " + $scope._selectedPaymentItem.PaidByFullName, 40, 95);


            //Billing summary box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(30, 130, 200, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Payment Summary", 40, 150);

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
            pdf.rect(30, 170, 200, 250, 'F');

            // Item Description box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(240, 170, 380, 190, 'F');

            // Amount box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(620, 170, 190, 190, 'F');

            // total summary box body

            pdf.setDrawColor(232, 232, 232);
            pdf.rect(240, 370, 570, 50, 'S');


            //Billing summary items

            //pdf.setFontType("bold");
            //pdf.setFontSize(13);
            //pdf.setTextColor(132, 119, 119);
            //pdf.text("Bill Type", 40, 190);

            //pdf.setFontType("normal");
            //pdf.setFontSize(12);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text($scope._selectedBillItem.BillType, 40, 208);

            //pdf.setFontType("bold");
            //pdf.setFontSize(13);
            //pdf.setTextColor(132, 119, 119);
            //pdf.text("License Type", 40, 235);

            //pdf.setFontType("normal");
            //pdf.setFontSize(12);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text($scope._selectedBillItem.LicenseTypeName, 40, 253);

            //pdf.setFontType("normal");
            //pdf.setFontSize(11);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text("(" + $scope._selectedBillItem.LicenseSubTypeName + ")", 40, 268);


            //pdf.setFontType("bold");
            //pdf.setFontSize(13);
            //pdf.setTextColor(132, 119, 119);
            //pdf.text("Remarks", 40, 295);

            //pdf.setFontType("normal");
            //pdf.setFontSize(12);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text($scope._selectedBillItem.Remarks, 40, 313);


            //if ($scope._selectedBillItem.PaymentDate) {
            //    $scope.paymentDatePdf = $scope._selectedBillItem.PaidDate;
            //} else {
            //    $scope.paymentDatePdf = "Not paid";
            //}


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Payment Date", 40, 190);


            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope._selectedPaymentItem.PaidDate).format("MMM DD, YYYY"), 40, 208);

            //item description body items

            //pdf.rect(240, 220, 380, 100, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Bill Payments", 250, 190);

            var itemYCord = 210;


            $.each($scope._lstOfPaymentDetails, function (i, val) {
                var pdfBillType = val.BillType,
                    pdfBillId = val.BillId;

                if (pdfBillType !== '' && pdfBillType !== null) {
                    pdfBillType = "(" + pdfBillType + ")";
                }
                else {
                    pdfBillType = '';
                }

                if (pdfBillId !== '' && pdfBillId !== null) {
                    pdfBillId = "(" + pdfBillId + ")";
                }
                else {
                    pdfBillId = '';
                }
                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text("Bill Number : " + pdfBillId + ' ' + pdfBillType + ' ', 250, itemYCord);

                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text("$ " + val.PaidAmount.toString(), 630, itemYCord);

                //console.log(val.ItemName);

                itemYCord += 15;
            })

            //total summary

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Total Amount", 250, 390);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope._selectedPaymentItem.TotalAmount.toString(), 630, 390);

            //pdf.setFontType("bold");
            //pdf.setFontSize(12);
            //pdf.setTextColor(132, 119, 119);
            //pdf.text("Due Date", 250, 408);


            //pdf.setFontType("bold");
            //pdf.setFontSize(12);
            //pdf.setTextColor(100, 100, 100);
            //pdf.text($scope._selectedBillItem.DueDate, 630, 408);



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

        $scope.payNow = function () {
            $scope.$broadcast('openCreditCardSlider');
        }

    }]);

    module.controller('PlayerCreditCardCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService',
    function ($scope, API, $compile, $location, $timeout, CommonLookupService) {

        $scope.cc = {};

        var init = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: localStorage._TotalDueBalance,
                OrganizationId: 0,
                BillingAddressId: ""
            };
        }

        $timeout(function () {
            init();
        }, 1000);

        $scope.isCreditCardNumberValid = false;

        $scope.creditCardPayment = function () {
            

            if (confirm("Do you want to proceed with the payment?")) {
                var saveObj = {
                    OrganizationId: 0,
                    TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                    Remarks: "",
                    PaymentMethodSystemName: "",
                    CardType: "",
                    CardName: $scope.cc.CardName,
                    BillingAddressId: $scope.cc.BillingAddressId,
                    CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
                    CardCvv2: $scope.cc.CardCvv2,
                    CardExpirationMonth: $scope.cc.CardExpirationMonth,
                    CardExpirationYear: $scope.cc.CardExpirationYear
                };

                API.post("/License/BillPaymentUpdate", JSON.stringify(saveObj)).then(function (data) {
                    alert("Thank you for your payment.");
                    global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
                    init();
                    setTimeout(function () { location.reload(); }, 1000);
                });
            }
        };

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }

        $scope.creditCardInfoSliderCompExp = function () {
            global.slideModalMinMax('#creditCardInfoSlider', '.page-header', 'S');
        }

        $scope.creditCardInfoSliderCloseBtn = function () {
            global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
        }
        global.sliderResize();

        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        }

        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        }

        $scope.$on('openCreditCardSlider', function (evt, args) {
            global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
            getAddressList(true);
        });

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

        //Address section
        $scope._newAddress = {
            AddressId: 0,
            StreetNumber: '',
            StreetAddress: '',
            ApartmentSuite: '',
            City: '',
            StateProvince: '',
            ZipPostalCode: '',
            Country: '',
            AddressTypeId: '',
            AddressType: '',
            FirstName: "",
            LastName: "",
            PhoneNumber: "",
            Email: "",
            OrganizationId: 0
        };

        $scope.countryList = [];
        $scope.stateList = [];
        $scope.addressTypeList = [];
        $scope.addressList = [];

        var getCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.countryList = data;
                $scope._newAddress.Country = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
                $scope.onSelectedCountryChange($scope._newAddress.Country);
            });
        }

        $scope.onSelectedCountryChange = function (countryId) {
            if (!countryId) {
                return;
            }
            API.get("/Values/GetState/" + countryId).then(function (data) {
                $scope.stateList = data;
                $scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
            });
        }

        var getAddressList = function (init) {
            API.get("/Profile/GetBillingAddress").then(function (data) {
                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                if ($scope.addressList.length === 1) {
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
                if (init) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }

        var getAddressTypeList = function () {
            API.get("/Values/GetAddressType").then(function (data) {
                $scope.addressTypeList = data;
                var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
            });
        }

        getCountryList();
        getAddressTypeList();

        $scope._saveAddress = function () {
            //console.log(JSON.stringify($scope._newAddress));
            //return;
            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            });
        }

    }]);

    module.controller('EventPaymentPlayerCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', '$filter', 'dialogService', 'alertService', '$interval', 'SchedulerService', 'localStorageService',
    function ($scope, API, $compile, $location, $timeout, CommonLookupService, $filter, dialogService, alertService, $interval, SchedulerService, localStorageService) {

        $scope.cc = {};
        $scope.chkTermsPolicies = false;
        $scope._timer = "10:00";
        var timerSeconds = 600; // 10 mins
        var interval;
        $scope.PPNlogo = baseURL + '/WebContent/Assets/images/logo-sm.png';

        var init = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: 0,
                OrganizationId: 0,
                BillingAddressId: "",
                EventMetaId: 0
            };
            $scope.eventParams = {};
        }
        init();
        var _isParent = false;
        var _selectedChildUserId = 0;
        if (localStorage._UserType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
        }

        $scope.isCreditCardNumberValid = false;
        $scope._confirmationNumber = {};


        $scope._singleFeeForGroupEvent = false;
        $scope._singleFeeForGroupEventTotalAmt = 0;
        //Payment
        $scope.creditCardPayment = function () {

            if (!$scope.chkTermsPolicies) {
                alertService.showDialog("Terms & Conditions", "Please accept terms & conditions to proceed.")
                    .then(function () {
                    });
                return;
            }

            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
                .then(function () {
                    // yes

                    console.log($scope.cc.CardCvv2);
                 
                    var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent === undefined || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
                    var saveObj = {
                        TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                        Remarks: "Event sign up",
                        PaymentMethodSystemName: "CreditCard",
                        CardType: "",
                        CardName: $scope.cc.CardName,
                        BillingAddressId: $scope.cc.BillingAddressId,
                        CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
                        CardCvv2: $scope.cc.CardCvv2,
                        CardExpirationMonth: $scope.cc.CardExpirationMonth,
                        CardExpirationYear: $scope.cc.CardExpirationYear,
                        AutoSignUpForEvent: autoSignUpForEvent,
                        CouponCode: $scope._couponCode
                    };
                    var saveUrl = "/Scheduler/EventPaymentUpdate";
                    if ($scope.eventParams.MultipleEvents === true) {
                        saveObj.EventMetaIds = $scope.cc.EventMetaIds;
                        //console.log(JSON.stringify(saveObj.EventMetaIds));
                        //return;
                        saveUrl = "/Scheduler/MultipleEventPaymentUpdate";
                        if ($scope.eventParams.SingleFeeForGroupEvent === true) {
                            saveObj.ParentEventMetaId = $scope.eventParams.ParentEventMetaId;
                            saveObj.SingleFeeForGroupEvent = $scope.eventParams.SingleFeeForGroupEvent;
                        }
                    }
                    else {
                        saveObj.EventMetaId = $scope.cc.EventMetaId;
                    }
                    if (_isParent) {
                        saveObj.UserId = _selectedChildUserId;
                    } else {
                        saveObj.UserId = 0;
                    }
                    API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
                        $scope._confirmationNumber = data.Data;
                        $scope.paymentSuccessMsgSlider();
                    });
                }, function () {
                    // no
                });

        };

        $scope.cashOrChequePayment = function () {
            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
            .then(function () {
                //yes
                var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent === undefined || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
                var saveObj = {
                    AutoSignUpForEvent: autoSignUpForEvent,
                    CouponCode: $scope._couponCode,
                    UserId: (_isParent) ? _selectedChildUserId : 0
                };
                var saveUrl = "/Scheduler/EventPaymentUpdateCashCheque";
                if ($scope.eventParams.MultipleEvents === true) {
                    saveObj.EventMetaIds = $scope.cc.EventMetaIds;
                    saveUrl = "/Scheduler/MultipleEventPaymentUpdateCashCheque";
                }
                else {
                    saveObj.EventMetaId = $scope.cc.EventMetaId;
                }
                API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
                    global.slideModalShow('#creditCardInfoSlider', '.page-header', 'L');
                    setTimeout(function () { location.reload(); }, 500);
                });
            });
        };

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }

        $scope.creditCardInfoSliderCompExp = function () {
            global.slideModalMinMax('#creditCardInfoSlider', '.page-header', 'S');
        }

        $scope.creditCardInfoSliderCloseBtn = function () {
            global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
        }

        $scope.$on('openEventPaymentSlider', function (evt, args) {
            init();
            $scope.chkTermsPolicies = false;
            $("#tikCCTermsAndPolicy").prop("checked", false);

            var size = $(window).width() < 768 ? 'F' : 'S';
            global.slideModalShow('#creditCardInfoSlider', '.page-header', size);
            getAddressList(true);

            if (args.MultipleEvents === true) {
                $scope.cc.EventMetaIds = args.EventMetaIds;
            }
            else {
                $scope.cc.EventMetaId = args.EventMetaId;
            }

            $scope._singleFeeForGroupEvent = args.SingleFeeForGroupEvent;  //SingleFeeForGroupEvent flage
            $scope._singleFeeForGroupEventTotalAmt = args.TotalAmount; // if SingleFeeForGroupEvent is true then total amount assign .

            $scope._discountAmount = 0;
            $scope._couponCode = "";
            $scope.showAddDiscountCoupon = true;

            $scope.eventTitle = args.EventTitle;
            $scope.eventParams = args;

            // Get event fee
            $scope._applyDiscountCoupon(true);

            if (interval) {
                $interval.cancel(interval);
            }

            timerSeconds = 600;
            $scope._timer = "10:00";

            interval = $interval(function () {
                timerSeconds -= 1;
                $scope._timer = '0' + parseInt(timerSeconds / 60) + ':' + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));
            }, 999, 600);

        });

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();


        // payment success msg
        $scope.paymentSuccessMsgSlider = function () {
            global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
        }

        var paymentSuccessMsgClose = function () {

            global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
            //init();
            $timeout(function () {
                location.reload();
                // global.slideModalShow('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
                // SchedulerService.refreshEventDetail($scope.cc.EventMetaId, $scope.$parent);
            }, 1000);
        }

        $scope.evtPaymentMsgSliderCompExp = function () {
            global.slideModalMinMax('#evtPaymentMsgSlider', '.page-header', 'S');
        }

        $scope.evtPaymentMsgSliderCloseBtn = function () {
            global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
            paymentSuccessMsgClose();
        }

        //Address section
        $scope._newAddress = {
            AddressId: 0,
            StreetNumber: '',
            StreetAddress: '',
            ApartmentSuite: '',
            City: '',
            StateProvince: '',
            ZipPostalCode: '',
            Country: '',
            AddressTypeId: '',
            AddressType: '',
            FirstName: "",
            LastName: "",
            PhoneNumber: "",
            Email: "",
            OrganizationId: 0
        };

        var initNewAddress = function () {
            $scope._newAddress = {
                AddressId: 0,
                StreetNumber: '',
                StreetAddress: '',
                ApartmentSuite: '',
                City: '',
                StateProvince: ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '',
                ZipPostalCode: '',
                Country: ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '',
                AddressTypeId: '',
                AddressType: '',
                FirstName: "",
                LastName: "",
                PhoneNumber: "",
                Email: "",
                OrganizationId: 0
            };
            getAddressTypeList();
        };

        $scope.countryList = [];
        $scope.stateList = [];
        $scope.addressTypeList = [];
        $scope.addressList = [];

        var getCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.countryList = data;
                $scope._newAddress.Country = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
                $scope.onSelectedCountryChange($scope._newAddress.Country);
            });
        }

        $scope.onSelectedCountryChange = function (countryId) {
            if (!countryId) {
                return;
            }
            API.get("/Values/GetState/" + countryId).then(function (data) {
                $scope.stateList = data;
                $scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
            });
        }

        var getAddressList = function (init) {
            API.get("/Profile/GetBillingAddress").then(function (data) {
                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                //if ($scope.addressList.length === 1) {
                //    global.slideModalShow('#addressSlider', '.page-header', 'M');
                //}
                if (init && $scope.addressList.length !== 1) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }

        var getAddressTypeList = function () {
            API.get("/Values/GetAddressType").then(function (data) {
                $scope.addressTypeList = data;
                var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
            });
        }

        getCountryList();
        getAddressTypeList();

        $scope._saveAddress = function () {
            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
                initNewAddress();
            });
        }

        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        }

        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        }


        //To disable cash check payment for invitee
        $scope._disableCashCheck = false;

        //Discount coupon
        $scope._discountAmount = 0;
        $scope.totalAmountBeforeDiscount = 0;
        $scope._couponCode = "";
        $scope.showAddDiscountCoupon = true;
        $scope._applyDiscountCoupon = function (removeCoupon) {

            if (!removeCoupon && !$scope._couponCode) {
                return;
            }

            if (removeCoupon) {
                $scope._couponCode = "";
            }

            var couponCode = $scope._couponCode;
            var eventMetaId = $scope.cc.EventMetaId;
            var eventFeeUrl = "";

            if ($scope.eventParams.MultipleEvents === true) {
                eventMetaId = $scope.cc.EventMetaIds;
                eventFeeUrl = "/Scheduler/GetMultipleEventFee?eventMetaIds=" + eventMetaId.toString() + "&couponCode=" + couponCode;
                if (_isParent) {
                    eventFeeUrl = "/Scheduler/GetMultipleEventFee?eventMetaIds=" + eventMetaId.toString() + "&couponCode=" + couponCode + '&UserId=' + _selectedChildUserId;
                }
            }
            else {
                eventFeeUrl = "/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode;
                if (_isParent) {
                    eventFeeUrl = "/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode + "&UserId=" + _selectedChildUserId;
                }
            }

            API.get(eventFeeUrl, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                if (data) {
                    $scope.totalAmountBeforeDiscount = $filter('number')($scope.cc.TotalAmount, 2).replace(',', '');
                   // $scope.cc.TotalAmount = ($scope._singleFeeForGroupEvent == true) ? $scope._singleFeeForGroupEventTotalAmt : $filter('number')(data.CheckOutPrice, 2).replace(',', '');
                    $scope.cc.TotalAmount = $filter('number')(data.CheckOutPrice, 2).replace(',', '');
                    $scope._discountAmount = $filter('number')(data.DiscountAmount, 2).replace(',', '');
                    if (removeCoupon) {
                        $scope.showAddDiscountCoupon = true;
                        $scope._couponCode = "";
                    }
                    else {
                        $scope.showAddDiscountCoupon = false;
                    }

                    $scope._disableCashCheck = data.DisableCashCheck;
                }

            }, function (data) {
                $scope._couponCode = "";
            });

        }

        global.sliderResize();

    }]);

})(angular.module('PlayerModuleSPA'));