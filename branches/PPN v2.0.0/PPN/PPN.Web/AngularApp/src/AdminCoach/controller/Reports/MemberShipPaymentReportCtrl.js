

(function (module) {

    module.controller('MemberShipPaymentReportCtrl', ['$http', '$scope', 'API', '$location', '$timeout', '$compile', '$window', '$filter', 'dialogService',
        function ($http, $scope, API, $location, $timeout, $compile, $window, $filter, dialogService) {

            var _orgId = 0;

            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            $scope.isPending = false;
            $scope.isPaid = false;

            $scope._processWith = "CR";

            $scope.listOfYear = [];
            var date = new Date();
            var currentYear = date.getFullYear();
            var currentMonth = date.getMonth() + 1;
            var createYears = function () {
                var startYear = 2016;
                for (var i = startYear; i <= (currentYear + 1); i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            }; createYears();

            $scope.month = '';
            $scope.year = '';
            $scope.month = currentMonth;
            $scope.year = currentYear;

            $scope._searchPlayerName = '';

            var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
            $scope._startDate = $scope.month + '/' + 1 + '/' + $scope.year;
            $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');

            $scope.cashChequePaymentModel = {};

            $scope.unverifiedAmountDetailModel = {};

            $scope._listOfPaymentHistory = [];

            $scope._selectedPlayerOrgMembershipBillIdList = [];

            $scope._partiallySuccesPaymentError = [];
            $scope._remarksMessage = "";

            $scope.setStartDateAndEndDate = function () {
                var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                $scope._startDate = $scope.month + '/' + 1 + '/' + $scope.year;
                $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            };

            $scope.reloadMembershipPaymentGrid = function () {
                $scope.reloadMembershipPaymentRpt();
            };


            $scope.tooltipContentA = function (d) {
                return d.ErrorRemarks;
            };
            var isFormUnverifiedAmt = false;



            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
            $scope.rptMemberShipPaymentGridOptions = {

                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["OrgMembershipBill"] || [];
                        },
                        total: function (data) {
                            return data["Pagination"].TotalRecords || 0;
                        }
                    },
                    transport: {
                        read: function (e) {

                            var dir = "asc";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            $scope.filterOptions = {
                                OrganizationId: _orgId,
                                PageNumber: e.data.page,
                                PageSize: e.data.pageSize,
                                GetFor: 'paymenthistory',
                                BillFromDate: $scope._startDate,
                                BillToDate: $scope._endDate,
                                ShowAll: 0,
                                SearchText: $scope._searchPlayerName
                            };

                            //API.getWithParams('/OrgMembership/OrgMembershipBillCoach', $scope.filterOptions, true).then(function (data) {
                            //	if (data !== undefined && data !== null) {
                            //		e.success(data["Data"]);
                            //	}
                            //	else {
                            //		e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                            //	}
                            //}, function (err) {
                            //	console.log(err);
                            //	e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                            //});

                            API.getWithParams('/OrgMembership/OrgMembershipBillCoachV2', $scope.filterOptions, true).then(function (data) {
                                if (data !== undefined && data !== null) {
                                    e.success(data["Data"]);
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                                }

                            }, function (err) {
                                console.log(err);
                                e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                            });
                        }
                    },
                    pageSize: 25,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#rptIrptMemberShipPaymentTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 25,
                    pageSizes: [25, 50, 75, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                    {
                        title: "Invoice No.",
                        width: 60,
                        headerTemplate: '<span kendo-tooltip k-content="\'Invoice No.\'">Invoice No.</span>'
                    },
                    {
                        title: "Player Name",
                        field: "PlayerName",
                        width: 130,
                        headerTemplate: '<span kendo-tooltip k-content="\'Player Name\'">Player Name</span>'
                    },
                    {
                        title: "Category",
                        field: "MembershipFeeCategory",
                        width: 80,
                        headerTemplate: '<span kendo-tooltip k-content="\'Category\'">Category</span>'
                    },
                    {
                        title: "Type",
                        field: "MembershipTypeName",
                        width: 60
                    },
                    {
                        title: "Fee",
                        field: "MembershipFee",
                        width: 70
                    },
                    {
                        title: "Discount",
                        field: "DiscountAmt",
                        width: 70
                    },
                    {
                        title: "Paid Amount",
                        field: "PaidBillAmount",
                        width: 70,
                        headerTemplate: '<span kendo-tooltip k-content="\'Paid Amount\'">Paid Amount</span>'
                    },
                    {
                        title: "BillDueAmount",
                        field: "BillDueAmount",
                        width: 70,
                        headerTemplate: '<span kendo-tooltip k-content="\'Due Amount\'">Due Amount</span>'
                    },
                    {
                        title: "Unverified Amount",
                        field: "UnverifiedAmount",
                        width: 70,
                        headerTemplate: '<span kendo-tooltip k-content="\'Unverified Amount\'">Unverified Amount</span>'
                    },
                    {
                        title: "Bill Date",
                        width: 80,
                        headerTemplate: '<span kendo-tooltip k-content="\'Bill Date\'">Bill Date</span>'
                    },
                    {
                        title: "Paid Date",
                        width: 80,
                        headerTemplate: '<span kendo-tooltip k-content="\'Paid Date\'">Paid Date</span>'
                    },
                    {
                        title: "History",
                        field: "",
                        width: 80
                    }
                ]
            };

            $scope.playerOrgMembershipBillIdList = [];
            $scope._checkAllPlayerHaveSelected = function () {
                for (var i = 0; i < $scope._selectedPlayerOrgMembershipBillIdList.length; i++) {
                    $('#chk_player' + $scope._selectedPlayerOrgMembershipBillIdList[i]).prop('checked', true);
                }
            };
            $scope._isPendingReport = false;
            setTimeout(function () {
                $scope.rptMemberShipPendingPaymentGridOptions = {

                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["OrgMembershipBill"] || [];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {

                                var dir = "asc";
                                var field = "";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                $scope.filterOptions = {
                                    OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    GetFor: 'pending',
                                    BillFromDate: $scope._startDate,
                                    BillToDate: $scope._endDate,
                                    ShowAll: 0,
                                    SearchText: $scope._searchPlayerName
                                };

                                if ($scope._isPendingReport) {
                                    $scope.playerOrgMembershipBillIdList = [];
                                    API.getWithParams('/OrgMembership/OrgMembershipBillCoachV2', $scope.filterOptions, true).then(function (data) {
                                        if (data !== undefined && data !== null) {
                                            $scope.playerOrgMembershipBillIdList = data["Data"]["OrgMembershipBill"];
                                            e.success(data["Data"]);
                                            setTimeout(function () {
                                                $scope._checkAllPlayerHaveSelected();
                                            }, 500);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                                        }

                                    }, function (err) {
                                        console.log(err);
                                        e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                                    });
                                } else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                                }
                            }
                        },
                        pageSize: 25,
                        serverPaging: true,
                        serverSorting: true
                    },

                    rowTemplate: kendo.template($("#rptIrptMemberShipPendingPaymentTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 25,
                        pageSizes: [25, 50, 75, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            headerTemplate: "<input type='checkbox'  class='k-checkbox' id='chk_player' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_player'></label>",
                            width: 20
                        },
                        {
                            title: "Invoice No.",
                            width: 60,
                            headerTemplate: '<span kendo-tooltip k-content="\'Invoice No.\'">Invoice No.</span>'
                        },
                        {
                            title: "Player Name",
                            field: "PlayerName",
                            width: 100,
                            headerTemplate: '<span kendo-tooltip k-content="\'Player Name\'">Player Name</span>'
                        }, {
                            title: "Category",
                            field: "MembershipFeeCategory",
                            width: 90
                        },
                        {
                            title: "Type",
                            field: "MembershipTypeName",
                            width: 50
                        },
                        {
                            title: "Fee",
                            field: "MembershipFee",
                            width: 60
                        },
                        {
                            title: "Discount Amount",
                            field: "DiscountAmt",
                            width: 60,
                            headerTemplate: '<span kendo-tooltip k-content="\'Discount Amount\'">Discount Amt</span>'
                        },
                        {
                            title: "Paid Amount",
                            field: "PaidBillAmount",
                            width: 80,
                            headerTemplate: '<span kendo-tooltip k-content="\'Paid Amount\'">Paid Amount</span>'
                        },
                        {
                            title: "<span><b> Due Amount</b></span>",
                            field: "BillDueAmount",
                            width: 80,
                            headerTemplate: '<span kendo-tooltip k-content="\'Due Amount\'">Due Amount</span>'
                        },
                        {
                            title: "Bill Date",
                            field: "",
                            width: 70,
                            headerTemplate: '<span kendo-tooltip k-content="\'Due Amount\'">Bill Dates</span>'
                        },
                        {
                            title: "Cash Check",
                            field: "",
                            width: 80,
                            headerTemplate: '<span kendo-tooltip k-content="\'Cash Check\'">Cash Check</span>'
                        },
                        {
                            title: "History",
                            field: "",
                            width: 90
                        },
                        {
                            title: "Action",
                            field: "",
                            width: 60
                        }
                    ]
                };
            });

            $scope.selectAllPlayers = function () {
                if ($('#chk_player').prop('checked')) {
                    for (var i = 0; i < $scope.playerOrgMembershipBillIdList.length; i++) {
                        $('#chk_player' + $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId).prop('checked', true);

                        var index = $scope._selectedPlayerOrgMembershipBillIdList.indexOf($scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId);
                        if (index < 0) {
                            if ($scope.playerOrgMembershipBillIdList[i].HasCreditCard && $scope._processWith === "CR") {
                                $scope._selectedPlayerOrgMembershipBillIdList.push($scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId);
                            }

                            if ($scope._processWith === "CC") {
                                $scope._selectedPlayerOrgMembershipBillIdList.push($scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId);
                            }
                        }
                    }
                }
                else {
                    for (var i = 0; i < $scope.playerOrgMembershipBillIdList.length; i++) {
                        $('#chk_player' + $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId).prop('checked', false);
                        $('#chk_player' + $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId).removeAttr('checked');

                        var index = $scope._selectedPlayerOrgMembershipBillIdList.indexOf($scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId);
                        if (index > -1) {
                            $scope._selectedPlayerOrgMembershipBillIdList.splice(index, 1);
                        }
                    }
                }
            };

            $scope.selectAllBills = function () {
                if ($('#chk_bill').prop('checked')) {
                    for (var i = 0; i < $scope.playerOrgMembershipBillIdList.length; i++) {
                        $('#chk_bill' + $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId).prop('checked', true);
                        $scope.MembershipBillsList = $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId;
                    }
                }
                else {
                    for (var i = 0; i < $scope.playerOrgMembershipBillIdList.length; i++) {
                        $('#chk_bill' + $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId).prop('checked', false);
                        $('#chk_bill' + $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId).removeAttr('checked');
                        $scope.MembershipBillsList = $scope.playerOrgMembershipBillIdList[i].OrgMembershipBillId;
                    }
                }
            };
            var selectedBillsList = [];

            $scope.getCurrentBillsItem = function (item) {
                if ($('#chk_allBills' + item.OrgMembershipBillId).prop('checked')) {
                    selectedBillsList.push(item.OrgMembershipBillId);
                }
                $scope.MembershipBillsList = selectedBillsList;
            };

            $scope.getCurrentMembershipItem = function (item) {
                if ($('#chk_player' + item.OrgMembershipBillId).prop('checked')) {
                    var index = $scope._selectedPlayerOrgMembershipBillIdList.indexOf(item.OrgMembershipBillId);
                    if (index < 0) {
                        if (item.HasCreditCard && $scope._processWith === 'CR') {
                            $scope._selectedPlayerOrgMembershipBillIdList.push(item.OrgMembershipBillId);
                            console.log('item pushed');
                        }
                        if ($scope._processWith === 'CC') {
                            $scope._selectedPlayerOrgMembershipBillIdList.push(item.OrgMembershipBillId);
                            console.log('item pushed');
                        }
                    } else {
                        var index = $scope._selectedPlayerOrgMembershipBillIdList.indexOf(item.OrgMembershipBillId);
                        if (index > -1) {
                            $scope._selectedPlayerOrgMembershipBillIdList.splice(index, 1);
                            $('#chk_player' + item.OrgMembershipBillId).prop('checked', false);
                        }

                    }
                } else {
                    var index = $scope._selectedPlayerOrgMembershipBillIdList.indexOf(item.OrgMembershipBillId);
                    if (index > -1) {
                        $scope._selectedPlayerOrgMembershipBillIdList.splice(index, 1);
                        console.log('item removed');
                    }
                }
            };

            $scope.deleteMemberShipBills = function (item) {
                if (confirm("Do you want to delete membership bill ?")) {
                    var membershipBillsIds = "";
                    var url = "";

                    url = "/OrgMembership/DeleteMembershipBill/" + item;

                    API.delete(url).then(function (data) {
                        $scope._getPendingPaymentReport();
                    });
                }
            };

            $scope.updateBill = function (item) {
                $scope.updateMemberShip = {
                    PlayerName: item.PlayerName,
                    MembershipFee: item.MembershipFee,
                    BillTotalAmt: item.BillTotalAmt,
                    OrgMembershipBillId: item.OrgMembershipBillId,
                    DiscountAmt: item.DiscountAmt,
                    OrganizationId: _orgId,
                    Remarks: item.Remarks
                };
                global.slideModalShow('#updateMemberShipBillSlider', '.page-header', 'S');
            };

            $scope._calcTotalAmt = function () {
                var memFee = $scope.updateMemberShip.MembershipFee || 0,
                    disAmt = $scope.updateMemberShip.DiscountAmt || 0,
                    totalAmt = 0;

                if (memFee <= 0) {
                    $scope.updateMemberShip.MembershipFee = 0;
                    $scope.updateMemberShip.DiscountAmt = 0.00;
                    $scope.updateMemberShip.BillTotalAmt = 0;
                    return;
                }
                if (disAmt > memFee) {
                    $scope.updateMemberShip.DiscountAmt = memFee > 0 ? $filter('number')(memFee, 2) : 0.00;
                    $scope.updateMemberShip.BillTotalAmt = 0;

                    alert("Discount amount cannot be more than membership fee");
                    $scope.updateMemberShip.DiscountAmt = memFee;
                    return;
                }
                totalAmt = memFee - disAmt;
                $scope.updateMemberShip.BillTotalAmt = totalAmt;
            };

            var isMultipelBill = false;

            $scope._getPendingPaymentReport = function () {
                $scope._searchPlayerName = "";
                $scope._isPendingReport = true;
                var gridPending = $("#rptMemberShipPendingPaymentGrid").data("kendoGrid");
                gridPending.dataSource.page(1);
            };

            $scope._getPaidPaymentReport = function () {
                isFormUnverifiedAmt = false;
                $scope._searchPlayerName = "";
                $scope._isPendingReport = false;
                var grid = $("#rptMemberShipPaymentGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };

            $scope.reloadMembershipPaymentRpt = function () {
                if (!$scope._isPendingReport) {
                    var grid = $("#rptMemberShipPaymentGrid").data("kendoGrid");
                    grid.dataSource.page(1);
                } else {
                    var gridPending = $("#rptMemberShipPendingPaymentGrid").data("kendoGrid");
                    gridPending.dataSource.page(1);
                }
            };

            $scope.getPlayerPublicProfile = function (userId) {
                $scope.$broadcast('playerPublicProfile', { UserId: userId });
            };

            var currentReqModel = {};
            $scope._totalBalanceDueListGet = function (item, isOpenedPaySlider, isOpeneDueSlider) {

                $scope._totalBalanceDueList = [];
                var requestModel = {};
                requestModel.GetFor = 'pending';
                requestModel.ShowAll = 1;
                requestModel.UserId = item.UserId;

                requestModel.OrganizationId = _orgId;
                requestModel.BillFromDate = $scope._startDate;
                requestModel.BillFromDate = $scope._endDate;
                currentReqModel = requestModel;
                $scope.cashChequePaymentModel.PlayerName = item.PlayerName;
                API.getWithParams("/OrgMembership/OrgMembershipBillCoachV2", requestModel, { ShowLoader: true }).then(function (data) {
                    angular.copy(data.Data.OrgMembershipBill, $scope._totalBalanceDueList);
                    if (data.Data.OrgMembershipBill.length === 1) {
                        if (!isOpenedPaySlider) {
                            isOpenedPaySlider = true;
                            global.slideModalShow('#CashChequePaymentByCoachSlider', '.page-header', 'S');
                        }
                    } else {
                        if (!isOpeneDueSlider) {
                            isOpeneDueSlider = true;
                            global.slideModalShow('#ShowTotalBalanceDueSlider', '.page-header', 'S');
                        }
                    }
                });
            };

            $scope._saveUpdatedMemeberShipBill = function () {
                var params = {};
                params.OrganizationId = _orgId;
                params.OrgMembershipBillId = $scope.updateMemberShip.OrgMembershipBillId;
                params.DiscountAmt = $scope.updateMemberShip.DiscountAmt;
                params.Remarks = $scope.updateMemberShip.Remarks;
                params.MembershipFee = $scope.updateMemberShip.MembershipFee;
                API.post("/OrgMembership/UpdateOrgMembershipBill", params, { ShowLoader: true }).then(function (data) {
                    $scope.updateMemberShipBillSliderCloseBtn();
                });
                $scope.$emit('eventEmitedName', null);
            };

            $scope._allPaymentHistory = function (item) {
                var getModel = {
                    OrgId: _orgId,
                    GetFor: 'paymenthistory',
                    ShowAll: 1,
                    UserId: item.UserId
                };
                API.getWithParams('/OrgMembership/OrgMembershipBillPlayerV2', getModel, true).then(function (data) {
                    if (data && data.Data) {
                        $scope._listOfPaymentHistory = data.Data.OrgMembershipBill;
                        global.slideModalShow('#MembershipPaymentHistoryAllSlider', '.page-header', 'M');
                    }
                }, function (err) {
                    console.log(err);
                });
            };

            $scope.getDetailsOfMembershipPaid = function (item) {

                console.log(item.OrgMembershipBillId);
                API.get('/OrgMembership/OrgMembershipPaidDetails/' + item.OrgMembershipBillId).then(function (result) {
                    $scope._membershipDetailList = result.Data;
                    global.slideModalShow('#MembershipPaidDetailsByCoachSlider', '.page-header', 'M');
                });
            };

            $scope.MembershipPaidDetailsByCoachSliderCloseBtn = function () {
                global.slideModalShow('#MembershipPaidDetailsByCoachSlider', '.page-header', 'M');
                $('#MembershipPaidDetailsByCoachSlider.popupSlide').attr('size', '');
            };


            $scope._payCashChequeByCoachToPlayer = function (item) {
                $scope.cashChequePaymentModel.IsEnableMakePartialPaymentCheckBox = true;
                $scope.cashChequePaymentModel.PlayerUserId = item.UserId;
                $scope.cashChequePaymentModel.OrgMembershipBillId = item.OrgMembershipBillId;
                $scope.cashChequePaymentModel.PendingAmount = item.BillDueAmount;
                $scope.cashChequePaymentModel.PlayerName = item.PlayerName;
                $scope.cashChequePaymentModel.ChequeNumber = "";
                $scope.cashChequePaymentModel.IsEnablePartialPayment = false;
                $scope.cashChequePaymentModel.RemainAmount = 0.00;
                $scope.cashChequePaymentModel.EnteredAmount = item.BillDueAmount;
                //if (item.BillDueAmount == item.PendingAmount) {
                //    global.slideModalShow('#CashChequePaymentByCoachSlider', '.page-header', 'S');
                //} else {
                //    $scope._totalBalanceDueListGet(item);
                //}
                $scope._totalBalanceDueListGet(item, false, false);
            };

            $scope._payCashChequeByCoachToPlayerMultipleBill = function (item) {
                $scope.cashChequePaymentModel.IsEnableMakePartialPaymentCheckBox = true;
                isMultipelBill = true;
                $scope.cashChequePaymentModel.PlayerUserId = item.UserId;
                $scope.cashChequePaymentModel.OrgMembershipBillId = item.OrgMembershipBillId;
                $scope.cashChequePaymentModel.PendingAmount = item.BillDueAmount;
                $scope.cashChequePaymentModel.PlayerName = item.PlayerName;
                $scope.cashChequePaymentModel.ChequeNumber = "";
                $scope.cashChequePaymentModel.IsEnablePartialPayment = false;
                $scope.cashChequePaymentModel.RemainAmount = 0.00;
                $scope.cashChequePaymentModel.EnteredAmount = item.BillDueAmount;
                $('#errorMessageCoachSide').hide();
                global.slideModalShow('#CashChequePaymentByCoachSlider', '.page-header', 'S');
            };

            $scope.saveCashChequePaymentByCoach = function () {
                if (!$scope.cashChequePaymentModel.EnteredAmount) {
                    return;
                }

                var sendToObjData = {
                    PlayerUserId: $scope.cashChequePaymentModel.PlayerUserId,
                    OrgMembershipBillId: $scope.cashChequePaymentModel.OrgMembershipBillId,
                    PaidAmount: $scope.cashChequePaymentModel.EnteredAmount,
                    BaseAmount: $scope.cashChequePaymentModel.EnteredAmount,
                    PlayerName: $scope.cashChequePaymentModel.PlayerName,
                    ChequeNumber: $scope.cashChequePaymentModel.ChequeNumber,
                    OrgMembershipPaymentId: ($scope.cashChequePaymentModel.OrgMembershipPaymentId && $scope.cashChequePaymentModel.OrgMembershipPaymentId > 0) ? $scope.cashChequePaymentModel.OrgMembershipPaymentId : null
                };
                if (confirm('Are you sure?')) {
                    API.post('/OrgMembership/CashCheckMembershipPaymentCoachV2', sendToObjData).then(function (data) {

                        if (isFormUnverifiedAmt) {
                            $scope.unverifiedAmountDtl(_currentUnverifiedInvoiceData, true);
                            $scope.CashChequePaymentByCoachSliderCloseBtn();
                            var grid = $("#rptMemberShipPaymentGrid").data("kendoGrid");
                            grid.dataSource.page(1);
                        } else {
                            $scope.CashChequePaymentByCoachSliderCloseBtn();
                            $scope._getPendingPaymentReport();
                            $scope._totalBalanceDueListGet(currentReqModel, true, true);
                        }

                    });
                }
            };


            $scope.$watch('cashChequePaymentModel.EnteredAmount', function () {

                if (parseFloat($scope.cashChequePaymentModel.EnteredAmount) > parseFloat($scope.cashChequePaymentModel.PendingAmount)) {
                    $scope.cashChequePaymentModel.EnteredAmount = $scope.cashChequePaymentModel.PendingAmount;
                    $('#errorMessageCoachSide').show();
                } else {
                    if ($scope.cashChequePaymentModel.EnteredAmount && $scope.cashChequePaymentModel.EnteredAmount === 0 || $scope.cashChequePaymentModel.EnteredAmount === '0') {
                        $('#errorMessageCoachSide').text("Entered amount cant not be empty or zero");
                        $('#errorMessageCoachSide').show();
                        $scope.cashChequePaymentModel.EnteredAmount = $scope.cashChequePaymentModel.PendingAmount;
                    }
                }
                setTimeout(function () {
                    $("#errorMessageCoachSide").fadeOut(3000);
                }, 3000);

            }, true);

            $scope.processWithChange = function (value) {
                $scope._selectedPlayerOrgMembershipBillIdList = [];
                $scope._getPendingPaymentReport();
            };

            $scope.cancelUnverifiedPayments = function (item) {

                dialogService.showDialog('Cancel Confirmation', 'Are you sure you want to cancel ? ')
                    .then(function () {
                        API.get('/OrgMembership/OrgMembershipUnverifiedPaymentsCancel/' + item.OrgMembershipPaymentId).then(function (data) {
                            $scope.unverifiedAmountDtl(_currentUnverifiedInvoiceData, true);
                        });
                    });
            };

            $scope._processPendingMembershipPayment = function () {
                var sendToObj = {
                    OrgMembershipBillIds: [],
                    OrganizationId: 0
                };
                sendToObj.OrgMembershipBillIds = $scope._selectedPlayerOrgMembershipBillIdList;
                sendToObj.OrganizationId = _orgId;
                var confirmMessage = "";

                if ($scope._processWith === "CR") {
                    confirmMessage = 'Are you sure want to process?\nTransaction Fee and Credit Card Fee are added for payments using credit cards.';
                }

                if($scope._processWith === "CC"){
                    confirmMessage = 'Are you sure want to process?';
                }

                if (confirm(confirmMessage)) {

                    var config = {
                        HideSuccessMsgForMsgCodes: ["IsPartialSuccess"]
                    };
                    var url = "";
                    if ($scope._processWith === "CR") {
                        url = "/OrgMembership/PendingBillPaymentProcess";
                    }
                    if ($scope._processWith === "CC") {
                        url = "/OrgMembership/PendingBillPaymentProcessCashCheck";
                    }
                    API.post(url, sendToObj, config).then(function (data) {

                        for (var i = 0; i < $scope._selectedPlayerOrgMembershipBillIdList.length; i++) {
                            $('#chk_player' + $scope._selectedPlayerOrgMembershipBillIdList[i]).prop('checked', false);
                        }
                        $scope._selectedPlayerOrgMembershipBillIdList = [];
                        $scope.reloadMembershipPaymentRpt();
                        $('#chk_player').prop('checked', false);

                        try {
                            if (data.IsPartialError) {
                                if (data.Message && data.Message.length > 0) {
                                    var htmlValue = "";
                                    $scope._partiallySuccesPaymentError = data.Message;
                                    //$('#partialPaymentErrorMessage').show();
                                    //$('#partialPaymentErrorAppendId').html("");
                                    //htmlValue += "<p>Payment process was partially success.<a ng-click='getErrorList(_partiallySuccesPaymentError)' style='cursor:pointer;color:blue;'>View</a> unsuccessful payments details.</p>";
                                    //$('#partialPaymentErrorAppendId').html(htmlValue);
                                    //$compile($("#partialPaymentErrorAppendId").contents())($scope);

                                    $scope.getErrorList($scope._partiallySuccesPaymentError);
                                    setTimeout(function () {
                                        $('#partialPaymentErrorMessage').show();
                                    }, 500);
                                }
                            }
                        } catch (e) {
                            //console.log(e);
                        }
                    }, function (err) {
                        try {
                            if (err && err.IsPartialError) {
                                if (err.Message && err.Message.length > 0) {
                                    var htmlValue = "";
                                    $scope._partiallySuccesPaymentError = err.Message;
                                    //$('#partialPaymentErrorMessage').show();
                                    //$('#partialPaymentErrorAppendId').html("");
                                    //htmlValue += "<p><p  style='cursor:pointer;color:blue;'> <a ng-click='getErrorList(_partiallySuccesPaymentError)'>View</a></p> unsuccessful payments details.</p>";
                                    //$('#partialPaymentErrorAppendId').html(htmlValue);
                                    //$compile($("#partialPaymentErrorAppendId").contents())($scope);
                                    $scope.getErrorList($scope._partiallySuccesPaymentError);
                                    setTimeout(function () {
                                        $('#partialSuccessMsgId').hide();
                                    }, 500);
                                }
                            }
                        } catch (e) {
                            console.log(e);
                        }

                        $scope.reloadMembershipPaymentRpt();
                        for (var i = 0; i < $scope._selectedPlayerOrgMembershipBillIdList.length; i++) {
                            $('#chk_player' + $scope._selectedPlayerOrgMembershipBillIdList[i]).prop('checked', false);
                        }
                        $scope._selectedPlayerOrgMembershipBillIdList = [];
                    });
                }
            };

            var _currentUnverifiedInvoiceData = {};
            //////////////UnverifiedAmountDtl
            $scope.unverifiedAmountDtl = function (dataItem, isOpenSlider) {
                _currentUnverifiedInvoiceData = dataItem;
                $scope.unverifiedAmountDetailModel.PlayerName = dataItem.PlayerName;
                API.get('/OrgMembership/OrgMembershipPaidDetailsUnverified/' + dataItem.OrgMembershipBillId + '/' + 'Unverified').then(function (data) {
                    $scope.unverifiedAmountDetailModel.UnverifiedAmtList = data.Data;
                    if (!isOpenSlider) {
                        global.slideModalShow('#UnverifiedAmountDetailSlider', '.page-header', 'S');
                    }
                });
            };
            $scope.UnverifiedAmountDetailSliderCloseBtn = function () {
                global.slideModalShow('#UnverifiedAmountDetailSlider', '.page-header', 'S');
                $('#UnverifiedAmountDetailSlider.popupSlide').attr('size', '');
                $scope._getPaidPaymentReport();
            };
            $scope.UnverifiedAmountDetailSliderCompExp = function () {
                global.slideModalMinMax('#UnverifiedAmountDetailSlider', '.page-header', 'S');
            };
            $scope._payUnvefiyAmt = function (item) {
                isFormUnverifiedAmt = true;
                $scope.cashChequePaymentModel.IsEnableMakePartialPaymentCheckBox = false;
                $scope.cashChequePaymentModel.PlayerUserId = _currentUnverifiedInvoiceData.UserId;
                $scope.cashChequePaymentModel.OrgMembershipBillId = _currentUnverifiedInvoiceData.OrgMembershipBillId;
                $scope.cashChequePaymentModel.PendingAmount = item.PaidAmount;
                $scope.cashChequePaymentModel.PlayerName = _currentUnverifiedInvoiceData.PlayerName;
                $scope.cashChequePaymentModel.ChequeNumber = "";
                $scope.cashChequePaymentModel.IsEnablePartialPayment = false;
                $scope.cashChequePaymentModel.EnteredAmount = item.PaidAmount;
                $scope.cashChequePaymentModel.OrgMembershipPaymentId = item.OrgMembershipPaymentId;
                $('#errorMessageCoachSide').hide();
                global.slideModalShow('#CashChequePaymentByCoachSlider', '.page-header', 'S');
            };
            //////////////UnverifiedAmountDtl

            $scope.getErrorList = function (errorList) {
                global.slideModalShow('#PartialSuccessedErrorDisplaySlider', '.page-header', 'S');
            };

            $scope.PartialSuccessedErrorDisplaySliderCloseBtn = function () {
                global.slideModalShow('#PartialSuccessedErrorDisplaySlider', '.page-header', 'S');
                $('#PartialSuccessedErrorDisplaySlider.popupSlide').attr('size', '');
            };
            $scope.PartialSuccessedErrorDisplaySliderCompExp = function () {
                global.slideModalMinMax('#PartialSuccessedErrorDisplaySlider', '.page-header', 'S');
            };

            $scope.MembershipPaymentHistoryAllSliderCloseBtn = function () {
                global.slideModalShow('#MembershipPaymentHistoryAllSlider', '.page-header', 'M');
            };
            $scope.MembershipPaymentHistoryAllSliderCompExp = function () {
                global.slideModalMinMax('#MembershipPaymentHistoryAllSlider', '.page-header', 'M');
            };

            $scope.CashChequePaymentByCoachSliderCloseBtn = function () {
                global.slideModalShow('#CashChequePaymentByCoachSlider', '.page-header', 'S');
                $('#CashChequePaymentByCoachSlider.popupSlide').attr('size', '');
            };
            $scope.CashChequePaymentByCoachSliderCompExp = function () {
                global.slideModalMinMax('#CashChequePaymentByCoachSlider', '.page-header', 'S');
            };
            $scope.updateMemberShipBillSliderCloseBtn = function () {
                global.slideModalShow('#updateMemberShipBillSlider', '.page-header', 'S');
                $('#updateMemberShipBillSlider.popupSlide').attr('size', '');
                $scope.$emit('eventEmitedName', null);
            };

            $scope.$on('eventEmitedName', function (event, data) {
                $scope._getPendingPaymentReport();
            });

            $scope.updateMemberShipBillSliderCompExp = function () {
                global.slideModalMinMax('#updateMemberShipBillSlider', '.page-header', 'S');
            };

            $scope.ShowTotalBalanceDueSliderCloseBtn = function () {
                isMultipelBill = false;
                currentReqModel = {};
                global.slideModalShow('#ShowTotalBalanceDueSlider', '.page-header', 'S');
                $('#ShowTotalBalanceDueSlider.popupSlide').attr('size', '');
            };
            $scope.ShowTotalBalanceDueSliderCompExp = function () {
                global.slideModalMinMax('#ShowTotalBalanceDueSlider', '.page-header', 'S');
            };


            $scope.viewRemarks = function (value) {
                $scope._remarksMessage = value;
                global.slideModalShow('#manualBillRemarksSlider', '.page-header', 'S');
            };

            $scope.manualBillRemarksSliderCloseBtn = function () {
                isMultipelBill = false;
                currentReqModel = {};
                global.slideModalShow('#manualBillRemarksSlider', '.page-header', 'S');
                $('#manualBillRemarksSlider.popupSlide').attr('size', '');
            };
            $scope.manualBillRemarksSliderCompExp = function () {
                global.slideModalMinMax('#manualBillRemarksSlider', '.page-header', 'S');
            };

            $timeout(function () {
                $scope._searchPlayerName = "";
            }, 2000);

        }]);


})(angular.module('AdminCoachModuleSPA'));