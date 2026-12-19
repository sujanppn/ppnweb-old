(function (module) {

    module.controller('SalesAgentcomissioncontrollerCtrl', ['$scope', 'API',
        function ($scope, API) {
            
            $scope.Salesagent = "Sales Agent";

            //Start and End date gap
            $scope._startDate = moment(new Date().toString()).format('MM/DD/YYYY');
            $scope._endDate = moment().add(30, 'days').format('MM/DD/YYYY');

            $scope._orgId = localStorage._OrgId;
            $scope._totalcomision = 0;
            $scope._currentOrgId = 0;

            var totalsalescomision = [];
            var addcomision = function () {
                var sumofcomision = 0;
                for (var i = 0; i < totalsalescomision.length; i++) {
                    sumofcomision += totalsalescomision[i].Commission;
                }
                $scope._totalcomision = sumofcomision;
            }

            $scope.salesagentRptGridOptions = {

                dataSource: {
                    schema: {
                        data: function (data) {
                            return data;
                        },
                        total: function (data) {
                            return 0;
                        }
                    },
                    transport: {
                        read: function (e) {
                            //var dir = "asc";
                            //var field = "EventTitle";
                            //if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            //    field = e.data.sort[0].field;
                            //    dir = e.data.sort[0].dir;
                            //}

                            var filterOptions = {
                                StartDate: $scope._startDate,
                                EndDate: $scope._endDate
                            };

                            API.getWithParams('/salesAgent/GetAgentCommissionSummary', filterOptions, { ShowLoader: true }).then(function (data) {

                                data = data.Data;
                                if (data !== undefined && data !== null) {
                                    e.success(data);
                                    totalsalescomision = data;
                                    console.log(JSON.stringify(totalsalescomision));
                                    setTimeout(function () {
                                        addcomision();
                                    }, 100);
                                }
                                else {
                                    e.success({});
                                }
                            }, function (err) {
                                e.success({});
                            });
                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                rowTemplate: kendo.template($("#salesagentReportGridOptionsRowTemplate").html()),
                sortable: true,
                groupable: false,
                pageSize: 20,
                columns: [
                    { field: "EffectiveDate", title: "From Date", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'From Date\'">From Date</span>' },
                    { field: "EffectiveToDate", title: "To Date", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'To Date\'">To Date</span>' },
                    { field: "OrganizationName", title: "Organization", width: "180px", headerTemplate: '<span kendo-tooltip k-content="\'Organization Name\'">Organization</span>' },
                    { field: "PPNLicense", title: "License Revenue", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'License Revenue\'">License Revenue</span>' },
                    { field: "EventFee", title: "Event Fee Revenue", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'Event Fee Revenue\'">Event Fee Revenue</span>' },
                    { field: "DiscountAmount", title: "Discount Applied", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'Discount Applied\'">Discount Applied</span>' },
                    { field: "TransactionFee", title: "Transaction Fee Revenue", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'Transaction Fee Revenue\'">Transaction Fee Revenue</span>' },
                    { field: "CreditCardFee", title: "Cr Card Fee Paid", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'Cr Card Fee Paid\'">Cr Card Fee Paid</span>' },
                    { field: "LicenseCommissionPercent", title: "License Commission(%)", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'License Commission(%)\'">License Commission(%)</span>' },
                    { field: "TxnCommissionPercent", title: "Txn Commission(%)", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'Txn Commission(%)\'">Txn Commission(%)</span>' },
                    { field: "Commission", title: "Commission Amount", width: "100px", headerTemplate: '<span kendo-tooltip k-content="\'Commission Amount\'">Commission Amount</span>' },
                    { field: "", title: "Action", width: 115 }
                ]

            };

            //$scope._paymenthistoryList = [];
            //for year
            
            //$scope.broadcastEvent = function () {
             
            //};

            $scope.showView = function (dataItem) {
                $scope.$broadcast('myEvent', {
                    _currentSelesAgentId: dataItem.SalesAgentId,
                    _orgName: dataItem.OrganizationName,
                    _currentOrgId: dataItem.OrganizationId
                });
            };

            $scope.salesagentRptSearch = function () {
                try { $scope.salesagentRptGridName.dataSource.read(); } catch (ex) { }
            };
        }]);

    module.controller('PaymentHistorySliderCtrl', ['$scope', 'API',
        function ($scope, API) {
            $scope._currentSelesAgentId = 0;
            $scope._orgName = "";
            $scope._currentOrgId = 0;

        var year = new Date().getFullYear();
        $scope.year = year;

        var years = [];
        for (var i = 2016; i <= (year + 1); i++) {
            years.push(i);
        }
        $scope.years = years;//loop use

        $scope._currentSelesAgentId = 0;
        $scope.getfullpaymentHistory = function () { getListOfpaymenthistory(); };

        var getListOfpaymenthistory = function () {
            var sendToObj = {};
            sendToObj.SalesAgentId = $scope._currentSelesAgentId;
            sendToObj.Year = $scope.year;
            sendToObj.OrgId = $scope._currentOrgId;

            if ($scope._currentSelesAgentId > 0) {
                API.getWithParams('/SalesAgent/GetAgentCommissionPaymentHistory', sendToObj).then(function (data) {
                    data = data.Data;
                    if (data !== undefined && data !== null) {
                        $scope._paymenthistoryList = data;

                       //getListOfpaymenthistory();
                       // global.slideModalShow('#PaymentHistorySlider', '.page-header', 'M');
                    }
                }, function (err) {
                });
            }
        };
  
        $scope.PaymentHistorySliderCloseBtn = function () {
            global.slideModalShow('#PaymentHistorySlider', '.page-header', 'M');
            $('#PaymentHistorySlider.popupSlide').removeAttr('size');

        };

        $scope.PaymentHistorySliderCompExp = function () {
            global.slideModalMinMax('#PaymentHistorySlider', '.page-header');
        };
        //$scope.printPaymentAndBalance = function () {
        //    $timeout(function () {
        //        window.print();
        //    }, 500);
        //};


        $scope.$on('myEvent', function (event, data) {
            $scope._currentSelesAgentId = data._currentSelesAgentId;
            $scope._orgName = data._orgName;
            $scope._currentOrgId = data._currentOrgId;
            getListOfpaymenthistory();
            global.slideModalShow('#PaymentHistorySlider', '.page-header', 'M');
        });

        $scope.printDiv = function (printtable) {
            var innerContents = document.getElementById(printtable).innerHTML;
            var popupWinindow = window.open('', '_blank', 'width=600,height=700,scrollbars=no,menubar=no,toolbar=no,location=no,status=no,titlebar=no');
            popupWinindow.document.open();
            popupWinindow.document.write('<html><head><style> table,th,td{ border: 1px solid black;  border-collapse: collapse;} </style></head><body onload="window.print()">' + innerContents + '</html>');
            popupWinindow.document.close();
        }
    }]);

})(angular.module('AdminCoachModuleSPA'));