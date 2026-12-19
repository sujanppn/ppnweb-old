
(function (module) {

    module.controller('OrgMembershipFeeCategoryCtrl', ['$scope', 'API', '$timeout', 'dialogService', '$rootScope',
        function ($scope, API, $timeout, dialogService, $rootScope) {

            window.document.title = "Organization Membership";

            var _orgId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== '0') {
                _orgId = localStorage._OrgId;
            }

            $scope._memFeeCategory = {};
            $scope._memberShipTotalCalcModel = {};
            var initMemFeeCategoryModel = function () {
                $scope._memFeeCategory = {
                    OrgMemberShipFeeCategoryId: 0,
                    FeeCategory: "",
                    MonthlyFeeAmount: 0,
                    YearlyFeeAmount: 0,
                    ShortName: "",
                    IsActive: true,
                    OrganizationId: _orgId,
                    TCandCCPaidByPlayer: true,
                    FeeMain: 0.00,
                    MonthlyBaseAmount: 0,
                    YearlyBaseAmount: 0,
                    HasFixedBillingDay: false,
                    MonthDayToBill: 1
                };
            };
            initMemFeeCategoryModel();
            $scope._orgMemberShipFeeCategoryList = [];

            $scope.currentFeeCategory = {};

            var initFeeCategoryGrid = function () {
                $scope.orgMembershipFeeCategoryGrid_kOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {

                                $scope._orgMemberShipFeeCategoryList = data['m_Item1'];
                                return data['m_Item1'];

                                // $scope._orgMemberShipFeeCategoryList = data['OrgMemberShipFeeCategory'];
                                // return data['OrgMemberShipFeeCategory'];
                            },
                            total: function (data) {
                                return data['m_Item2'].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "";
                                var field = "";

                                if (e.data.sort && e.data.sort[0]) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var params = {
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    OrganizationId: _orgId,
                                    // IsActive: true,
                                    ShowAll: false
                                };

                                API.getWithParams("/OrgMembership/OrgMemberShipFeeCategoryGetV2", params, { ShowLoader: true }).then(function (data) {
                                    $scope._memberShipTotalCalcModel = data.Data['m_Item3'];
                                    e.success(data.Data);
                                });

                            }
                        },
                        serverPaging: true,
                        serverSorting: false
                    },
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    sortable: true,
                    columns: [
                        { field: "FeeCategory", title: "Fee Category", width: 180 },
                        { field: "ShortName", title: "Short Name", width: 100 },
                        //{ field: "MonthlyBaseAmount", title: "Monthly Fee ($) (<span id='totalMonthlyFee' style='color:blue;'></span>)", width: 110 },
                        //{ field: "YearlyBaseAmount", title: "Annual Fee ($) (<span id='totalYearlyFee' style='color:blue;'></span>)", width: 110 },

                        { field: "MonthlyBaseAmount", title: "Monthly Fee ($)", width: 110 },
                        { field: "YearlyBaseAmount", title: "Annual Fee ($)", width: 110 },

                        { field: "IsActive", title: "Status", width: 50 },
                        { field: "", title: "Active Member", width: 110 },
                        { field: "", title: "Members", width: 80 },
                        { field: "", title: "Action", width: 120 }
                    ],
                    rowTemplate: kendo.template($("#orgMemFeeCategoryGrid_RowTemplate").html())
                };
                $timeout(function () {
                    $('#totalActiveId').text("");
                    $('#totalMonthlyFee').text("");
                    $('#totalYearlyFee').text("");

                    $('#totalActiveId').text($scope._memberShipTotalCalcModel.TotalActiveMemberCount);
                    $('#totalMonthlyFee').text($scope._memberShipTotalCalcModel.TotalMonthlyFeeAmount);
                    $('#totalYearlyFee').text($scope._memberShipTotalCalcModel.TotalYearlyFeeAmount);

                }, 1500);
            };

            initFeeCategoryGrid();

            var refreshGrid = function () {
                try {
                    $scope.orgMembershipFeeCategoryGrid.dataSource.read();
                } catch (e) {
                    console.log(e);
                }
            };

            $scope._addEditMembershipFeeCategory = function (item) {
                initMemFeeCategoryModel();

                if (item) {
                    angular.copy(item, $scope._memFeeCategory);
                }
                $scope.calculateMembershipFee();
                global.slideModalShow('#orgMembershipFeeFormSlider', '.page-header', 'S');
            };

            $scope._saveMembershipFeeCategory = function () {

                if (!$scope._memFeeCategory.HasFixedBillingDay)
                    $scope._memFeeCategory.MonthDayToBill = null;

                API.post("/OrgMembership/OrgMemberShipFeeCategoryUpdate", JSON.stringify($scope._memFeeCategory)).then(function (data) {
                    refreshGrid();
                    initMemFeeCategoryModel();
                    global.slideModalShow('#orgMembershipFeeFormSlider', '.page-header', 'S');
                });
            };

            $scope._deleteMembershipFeeCategory = function (orgMemberShipFeeCategoryId) {

                dialogService.showDialog('Delete Confirmation', 'Do you want to delete this membership category?')
                    .then(function () {
                        API.delete("/OrgMembership/OrgMemberShipFeeCategoryDelete/" + orgMemberShipFeeCategoryId).then(function (data) {
                            refreshGrid();
                        });
                    });
            };

            $rootScope.refreshGridRecallMembership = function () {
                refreshGrid();
            };

            $scope.orgMembershipFeeFormSliderCloseBtn = function () {
                global.slideModalShow('#orgMembershipFeeFormSlider', '.page-header', 'S');
                $('#orgMembershipFeeFormSlider.popupSlide').removeAttr('size');
            };

            $scope.orgMembershipFeeFormSliderCompExp = function () {
                global.slideModalMinMax('#orgMembershipFeeFormSlider', '.page-header');
            };

            $scope._openRegisterMemberForm = function () {

                $scope.$broadcast("OrgMembershipRegistrationForm", $scope.currentFeeCategory);
            };

            $scope._viewOrgMemberList = function (item) {
                if (!item) {
                    return;
                }

                $scope.currentFeeCategory = item;
                var params = {
                    FeeCategoryName: item.FeeCategory,
                    FeeCategoryId: item.OrgMemberShipFeeCategoryId,
                    MonthlyBaseAmount: item.MonthlyBaseAmount,
                    YearlyBaseAmount: item.YearlyBaseAmount,
                    TCandCCPaidByPlayer: item.TCandCCPaidByPlayer
                };

                $scope.$broadcast("OpenOrgMemberListSlider", params, refreshGrid);
            };

            var orgTrFeeSetting;
            var getTransactionFeeSetting = function () {
                API.get("/organization/GetPPNTransactionFee/" + _orgId).then(function (res) {
                    if (res.Data && res.Data.length) {
                        orgTrFeeSetting = res.Data;
                        orgTrFeeSetting.sort(function (a, b) { return a.UptoCost - b.UptoCost });
                    }
                });
            };
            getTransactionFeeSetting();

            var initMembershipFeeSummary = function () {
                $scope._membershipFeeSummary = {
                    MonthlyTrFee: 0.00,
                    MonthlyCrFee: 0.00,
                    MonthlyOrgReceives: 0.00,
                    YearlyTrFee: 0.00,
                    YearlyCrFee: 0.00,
                    YearlyOrgReceives: 0.00
                };
            };
            initMembershipFeeSummary();

            $scope.calculateMembershipFee = function () {

                var mainFee = 0.00;
                var mainfeeYear = 0.00;

                mainFee = parseFloat($scope._memFeeCategory.MonthlyBaseAmount);
                mainfeeYear = parseFloat($scope._memFeeCategory.YearlyBaseAmount);

                initMembershipFeeSummary();


                if (mainFee <= 0) {
                    $scope._membershipFeeSummary.MonthlyOrgReceives = 0.00;
                }
                else {

                    var transactionFeesByInvitee = false;
                    var creditCardFeesByInvitee = false;

                    $scope._membershipFeeSummary.MonthlyOrgReceives = mainFee;
                    $scope._memFeeCategory.MonthlyFeeAmount = mainFee;

                    if ($scope._memFeeCategory.TCandCCPaidByPlayer) {
                        transactionFeesByInvitee = true;
                        creditCardFeesByInvitee = true;
                    } else {
                        transactionFeesByInvitee = false;
                        creditCardFeesByInvitee = false;
                    }

                    if (orgTrFeeSetting.length) {
                        var a = orgTrFeeSetting.filter(function (p) { return mainFee > p.UptoCost; });
                        var len = a.length;
                        if (orgTrFeeSetting.length === a.length) len = len - 1;
                        $scope._membershipFeeSummary.MonthlyTrFee = parseFloat(orgTrFeeSetting[len].TransactionFee);
                    }
                    else {
                        $scope._membershipFeeSummary.MonthlyTrFee = 0.00;
                    }


                    var tempTransactionFee = $scope._membershipFeeSummary.MonthlyTrFee;
                    if (transactionFeesByInvitee !== true) {
                        tempTransactionFee = 0.00;
                    }
                    $scope._membershipFeeSummary.MonthlyCrFee = parseFloat((mainFee + tempTransactionFee) * 3.5 / 100) + 0.30;


                    if (creditCardFeesByInvitee == true) {
                        $scope._memFeeCategory.MonthlyFeeAmount = $scope._memFeeCategory.MonthlyFeeAmount + Math.round($scope._membershipFeeSummary.MonthlyCrFee * 100) / 100;
                    }
                    else {
                        $scope._membershipFeeSummary.MonthlyOrgReceives = $scope._membershipFeeSummary.MonthlyOrgReceives - Math.round($scope._membershipFeeSummary.MonthlyCrFee * 100) / 100;
                    }


                    if (transactionFeesByInvitee == true) {
                        $scope._memFeeCategory.MonthlyFeeAmount = $scope._memFeeCategory.MonthlyFeeAmount + Math.round($scope._membershipFeeSummary.MonthlyTrFee * 100) / 100;
                    }
                    else {
                        $scope._membershipFeeSummary.MonthlyOrgReceives = $scope._membershipFeeSummary.MonthlyOrgReceives - Math.round($scope._membershipFeeSummary.MonthlyTrFee * 100) / 100;
                    }

                }


                if (mainfeeYear <= 0) {
                    $scope._membershipFeeSummary.YearlyOrgReceives = 0.00;
                }
                else {


                    var transactionFeesByInvitee = false;
                    var creditCardFeesByInvitee = false;

                    $scope._membershipFeeSummary.YearlyOrgReceives = mainfeeYear;
                    $scope._memFeeCategory.YearlyFeeAmount = mainfeeYear;

                    if ($scope._memFeeCategory.TCandCCPaidByPlayer) {
                        transactionFeesByInvitee = true;
                        creditCardFeesByInvitee = true;
                    } else {
                        transactionFeesByInvitee = false;
                        creditCardFeesByInvitee = false;
                    }

                    if (orgTrFeeSetting.length) {
                        var a = orgTrFeeSetting.filter(function (p) { return mainfeeYear > p.UptoCost });
                        var len = a.length;
                        if (orgTrFeeSetting.length === a.length) len = len - 1;
                        $scope._membershipFeeSummary.YearlyTrFee = parseFloat(orgTrFeeSetting[len].TransactionFee);
                    }
                    else {
                        $scope._membershipFeeSummary.YearlyTrFee = 0.00;
                    }


                    var tempTransactionFee = $scope._membershipFeeSummary.YearlyTrFee;
                    if (transactionFeesByInvitee !== true) {
                        tempTransactionFee = 0.00;
                    }
                    $scope._membershipFeeSummary.YearlyCrFee = parseFloat((mainfeeYear + tempTransactionFee) * 3.5 / 100) + 0.30;


                    if (creditCardFeesByInvitee == true) {
                        $scope._memFeeCategory.YearlyFeeAmount = $scope._memFeeCategory.YearlyFeeAmount + Math.round($scope._membershipFeeSummary.YearlyCrFee * 100) / 100;
                    }
                    else {
                        $scope._membershipFeeSummary.YearlyOrgReceives = $scope._membershipFeeSummary.YearlyOrgReceives - Math.round($scope._membershipFeeSummary.YearlyCrFee * 100) / 100;
                    }


                    if (transactionFeesByInvitee == true) {
                        $scope._memFeeCategory.YearlyFeeAmount = $scope._memFeeCategory.YearlyFeeAmount + Math.round($scope._membershipFeeSummary.YearlyTrFee * 100) / 100;
                    }
                    else {
                        $scope._membershipFeeSummary.YearlyOrgReceives = $scope._membershipFeeSummary.YearlyOrgReceives - Math.round($scope._membershipFeeSummary.YearlyTrFee * 100) / 100;
                    }

                }

            }

        }]);

    module.controller('OrgMembershipRegistrationCtrl', ['$scope', 'API', '$timeout', 'dialogService', '$filter', '$rootScope',
        function ($scope, API, $timeout, dialogService, $filter, $rootScope) {

            var _orgId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== '0') {
                _orgId = localStorage._OrgId;
            }

            $scope.isAutoCancel = false;
            $scope.currentMemCategory = {};

            function monthDiff(d1, d2) {
                var months;
                months = (d2.getFullYear() - d1.getFullYear()) * 12;
                months -= d1.getMonth() + 1;
                months += d2.getMonth();
                return months <= 0 ? 0 : months;
            }

            $scope._memReg = {};
            var initialGridLoad = false;
            $scope._search = {};
            var callBackParentFunction = null;
            $scope._memberBill = {};
            $scope._currentMembershipData = {};
            var initMemRegistrationModel = function () {
                $scope._memReg = {
                    OrgMembershipRegistrationId: 0,
                    OrgMemberShipFeeCategoryId: 0,
                    MembershipTypeId: 1,
                    MembershipFee: 0.00,
                    DiscountAmt: 0.00,
                    TaxAmt: 0.00,
                    TotalAmt: 0.00,
                    EffectiveFromDate: moment().format("MM/DD/YYYY"),
                    EffectiveToDate: moment().add(1, 'years').format("MM/DD/YYYY"),
                    UserIds: "",
                    OrgId: _orgId,
                    IsSplitAmount: false,
                    NumberOfInstallment: 1,
                    BillDueDates: [],
                    IsDisabledOrgMemberShipFeeCategoryDD: true,
                    SetNextInvoiceDate: false,
                };
                $scope._formState = "add";
            };
            initMemRegistrationModel();
            var initOrgPlayersGridOptions = function () {
                $scope.orgPlayerMemberGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                var checkListCount = 0;
                                var dataList = data["Players"];
                                angular.forEach($scope.membersListPush, function (obj, key) {
                                    angular.forEach(dataList, function (dObj, key) {
                                        if (obj.UserId == dObj.UserId) {
                                            dObj.IsChecked = true;
                                            checkListCount = checkListCount + 1;
                                        }
                                    });
                                });
                                if (dataList.length == checkListCount) {
                                    $('#chk_ompAll').prop('checked', true);
                                }
                                else {
                                    $('#chk_ompAll').prop('checked', false);
                                }
                                $scope.membersList = dataList;

                                return data["Players"] || [];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "PlayerName";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var filterOptions = {
                                    OrgId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    UserStatuses: "activeUserstatus,inactiveUserstatus",
                                    PlayerName: $scope._search.searchText
                                };

                                if (initialGridLoad) {
                                    API.getWithParams('/orgplayer/Get', filterOptions, { ShowLoader: true }).then(function (data) {

                                        if (data) {
                                            angular.forEach(data.Data.Players, function (item, key) {
                                                if (item.UserProfileImage != null && item.UserProfileImage != '' && typeof item.UserProfileImage != 'undefined') {
                                                    item.UserProfileImage = item.UserProfileImage + global.getMillisecondQueryString();
                                                }
                                            });
                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                        }
                                    }, function (err) {

                                        e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                    });
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                }

                            }
                        },
                        pageSize: 100,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#om_orgPlayersRowTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 200,
                        pageSizes: [100, 200, 500, 1000, 2000],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_ompAll' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_ompAll'></label>",
                            width: 30
                        }, {
                            title: "",
                            field: "",
                            width: 50
                        }, {
                            title: "Player Name",
                            field: "PlayerName",
                            width: 150
                        }, {
                            title: "Gender",
                            field: "Gender",
                            width: 80
                        },
                        {
                            title: "Birth Date",
                            field: "BirthDate",
                            width: 150
                        },
                        {
                            title: "Graduation",
                            field: "GraduationYear",
                            width: 80
                        },
                        {
                            title: "Eval",
                            field: "Evaluation",
                            width: 50
                        },
                        {
                            title: "Status",
                            field: "UserStatus",
                            width: 100
                        }, {
                            title: "Contract",
                            field: "ContractStatus",
                            width: 100
                        }, {
                            title: "Seasons",
                            field: "AssociateSeasons",
                            width: 200,
                            sortable: false
                        },
                        {
                            title: "Membership",
                            field: "MembershipFeeCategoryShortName",
                            width: 100,
                            sortable: false
                        }
                    ]
                };
            };
            initOrgPlayersGridOptions();
            $scope.orgPlayerSearch = function () {
                initialGridLoad = true;
                $scope._search.searchText = '';
                try { $("#orgPlayerMemberGrid").data("kendoGrid").dataSource.read(); } catch (ex) { console.log(ex); }
            };
            $scope._memFeeCategory = {};
            $scope._listOfDueDateAndAmount = [];

            var isEditCalled = 0;

            $scope.$on("OrgMembershipRegistrationForm", function (event, params, cllBackFun) {

                callBackParentFunction = cllBackFun;
                _clearScopeValue();
                if (params) {
                    angular.copy(params, $scope._currentMembershipData);

                    $scope.currentMemCategory = {
                        InfoMessage: $scope._currentMembershipData.InfoMessage,
                        HasFixedBillingDay: $scope._currentMembershipData.HasFixedBillingDay
                    };
                }
                getMembershipFeeCategoryList();

            });

            var initMembershipFeeSummary = function () {
                $scope._membershipFeeSummary = {
                    TrFee: 0.00,
                    CrFee: 0.00,
                    OrgReceives: 0.00,
                    //YearlyTrFee: 0.00,
                    //YearlyCrFee: 0.00,
                    //YearlyOrgReceives: 0.00
                };
            };
            initMembershipFeeSummary();

            var orgTrFeeSetting;
            var getTransactionFeeSetting = function () {
                API.get("/organization/GetPPNTransactionFee/" + _orgId).then(function (res) {
                    if (res.Data && res.Data.length) {
                        orgTrFeeSetting = res.Data;
                        orgTrFeeSetting.sort(function (a, b) { return a.UptoCost - b.UptoCost; });
                    }
                });
            };
            getTransactionFeeSetting();


            $scope.GetOrgMembershipDetailById = function () {

                if ($scope._currentMembershipData && $scope._currentMembershipData.UserId && $scope._currentMembershipData.OrgMembershipRegistrationId) {

                    API.get("/OrgMembership/GetOrgMembershipDetailById?orgMembershipRegistrationId=" + $scope._currentMembershipData.OrgMembershipRegistrationId, { ShowLoader: true }).then(function (data) {
                        var mem = data.Data;
                        mem.EffectiveDate = (mem.EffectiveDate).split('T')[0];
                        mem.EffectiveToDate = (mem.EffectiveToDate).split('T')[0];
                        if (data.Data) {
                            $scope._memReg = {
                                OrgMembershipRegistrationId: mem.OrgMembershipRegistrationId,
                                OrgMemberShipFeeCategoryId: mem.OrgMembershipFeeCategoryId,
                                MembershipTypeId: mem.MembershipTypeId,
                                MembershipFee: mem.MembershipFee,
                                DiscountAmt: mem.DiscountAmt,
                                TotalAmt: mem.TotalAmt,
                                EffectiveFromDate: moment(mem.EffectiveDate).format("MM/DD/YYYY"),
                                EffectiveToDate: moment(mem.EffectiveToDate).format("MM/DD/YYYY"),
                                UserIds: mem.UserId,
                                OrgId: mem.OrganizationId,
                                UserFullName: mem.UserFullName,
                                NumberOfInstallment: mem.NumberOfInstallment || '',
                                CancelBy: mem.CancelBy,
                                IsDisabledOrgMemberShipFeeCategoryDD: true,
                                GenerateNextBillOn: mem.GenerateNextBillOn,
                                InfoMessage: mem.InfoMessage
                            };
                            $scope.isAutoCancel = mem.AutoCancelMembership;
                            $scope.membersListPush.push({ UserId: mem.UserId, Name: mem.UserFullName, index: mem.UserId });
                           

                            $scope._memberBill = {
                                OrgMembershipBillId: mem.OrgMembershipBillId,
                                IsBillPaid: mem.IsBillPaid || false,
                                TotalAmt: mem.TotalAmt,
                                BillFromDate: mem.BillFromDate,
                                BillToDate: mem.BillToDate,
                                BillAmount: mem.BillAmount
                            };
                        } else {
                            $scope.membersListPush.push({ UserId: $scope._currentMembershipData.UserId, Name: $scope._currentMembershipData.UserFullName, index: $scope._currentMembershipData.UserId });
                        }
                        $scope._formState = "edit";

                        $timeout(function () { $scope.onChangeFeeCategory(); }, 500);

                        if ($scope._memReg.NumberOfInstallment > 1) {
                            $scope._memReg.IsSplitAmount = true;
                            $timeout(function () { $scope.getPerInstallmentFee(); }, 500);
                        } else {
                            $scope._memReg.IsSplitAmount = false;
                            if ($scope._memReg.MembershipTypeId == 1) {
                                $scope._memReg.NumberOfInstallment = null;
                            }
                        }
                       
                        global.slideModalShow('#orgMembershipRegisterSlider', '.page-header', 'S');
                        $timeout(function () {
                            if ($scope._currentMembershipData && !$scope._currentMembershipData.OrgMembershipRegistrationId && !$scope._currentMembershipData.UserId) {
                                $scope._selectOrgMemberSlider();
                            }
                            $scope._memFeeCategory.TCandCCPaidByPlayer = $scope._currentMembershipData.TCandCCPaidByPlayer;
                        }, 500);
                    });
                }
                else {
                    if (!$scope._currentMembershipData.UserId) {
                        initMemRegistrationModel();
                        $scope._memberBill = {};
                        $scope._formState = "add";
                        $scope._memReg.OrgMemberShipFeeCategoryId = $scope._currentMembershipData.OrgMemberShipFeeCategoryId;
                        $scope._memReg.TotalAmt = 0.00;
                        $scope._memReg.DiscountAmt = 0.00;
                        $scope.isAutoCancel = false;
                        $timeout(function () { $scope.onChangeFeeCategory(); }, 500);
                        global.slideModalShow('#orgMembershipRegisterSlider', '.page-header', 'S'); //-- this too be need upcomment
                    } else {
                        initMemRegistrationModel();
                        $scope._memberBill = {};
                        $scope._formState = "edit";
                        $scope.membersListPush.push({ UserId: $scope._currentMembershipData.UserId, Name: $scope._currentMembershipData.UserFullName, index: $scope._currentMembershipData.UserId });
                        $scope._memReg.TotalAmt = 0.00;
                        $scope._memReg.DiscountAmt = 0.00;
                        $scope.isAutoCancel = false;
                        $timeout(function () { $scope.onChangeFeeCategory(); }, 500);
                        global.slideModalShow('#orgMembershipRegisterSlider', '.page-header', 'S');
                    }

                    $scope._memReg.NumberOfInstallment = "";
                    $timeout(function () {
                        if ($scope._currentMembershipData && !$scope._currentMembershipData.OrgMembershipRegistrationId && !$scope._currentMembershipData.UserId) {
                            $scope._selectOrgMemberSlider();
                        }
                        if ($scope._currentMembershipData.CallFrom === 'allplayer' && $scope._currentMembershipData && !$scope._currentMembershipData.OrgMembershipRegistrationId) {
                            $scope._memReg.IsDisabledOrgMemberShipFeeCategoryDD = false;
                        }
                    }, 500);
                }
            };

            $scope.orgMemberSelectSliderCloseBtn = function () {
                global.slideModalShow('#orgMemberSelectSlider', '.page-header', 'F');
                $('#orgMemberSelectSlider.popupSlide').removeAttr('size');
            };

            $scope.orgMemberSelectSliderCompExp = function () {
                global.slideModalMinMax('#orgMemberSelectSlider', '.page-header');
            };

            $scope._selectOrgMemberSlider = function () {
                $scope.orgPlayerSearch();
                global.slideModalShow('#orgMemberSelectSlider', '.page-header', 'F');
            };

            $scope.orgMembershipRegisterSliderCloseBtn = function () {
                isEditCalled = 0;
                global.slideModalShow('#orgMembershipRegisterSlider', '.page-header', 'S');
                $('#orgMembershipRegisterSlider.popupSlide').removeAttr('size');
            };

            $scope.orgMembershipRegisterSliderCompExp = function () {
                global.slideModalMinMax('#orgMembershipRegisterSlider', '.page-header');
            };

            $scope.splitStringToHtmlWithLineBreak = function (str) {
                try {
                    var html = "<ul class='listStyleBoldUl'>";
                    if (str) {
                        var arr = str.split(",");
                        for (var i = 0; i < arr.length; i++) {
                            html += "<li>" + arr[i] + "</li>";
                        }
                        html += "</ul>";
                        return html;
                    }
                    else {
                        return str;
                    }
                } catch (e) {
                    console.log(e);
                    return "";
                }
            };

            $scope._memFeeCategoryList = [];
            var getMembershipFeeCategoryList = function () {
                var params = {
                    PageNumber: 1,
                    PageSize: 100,
                    OrganizationId: _orgId,
                    IsActive: true,
                    ShowAll: true
                };

                API.getWithParams("/OrgMembership/OrgMemberShipFeeCategoryGet", params).then(function (data) {

                    $scope._memFeeCategoryList = [];
                    if (data.Data && data.Data.OrgMemberShipFeeCategory) {
                        $scope._memFeeCategoryList = data.Data.OrgMemberShipFeeCategory;
                        $scope.GetOrgMembershipDetailById();
                    }
                });
            };

            // Member list
            var _clearScopeValue = function () {
                $scope.membersListPush = [];
                $scope.membersList = [];
                $scope.membersIdList = [];
                $scope.orginalMembersNameList = [];
            };

            $scope.selectAllPlayers = function () {

                $scope.membersListPush = [];
                var len = $scope.membersList.length;
                if ($('#chk_ompAll').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        //  if (!$scope.membersList[i].OrgMembershipFeeCategoryId) {
                        $scope.membersListPush.push({ UserId: $scope.membersList[i].UserId, Name: $scope.membersList[i].PlayerName, index: $scope.membersList[i].UserId });
                        $('#chk_om' + $scope.membersList[i].UserId).prop('checked', true);
                        // }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {
                        angular.forEach($scope.membersListPush, function (obj, key) {
                            angular.forEach($scope.membersList, function (dObj, key) {
                                if (obj.UserId === dObj.UserId) {
                                    var index = global.getMatchedIndexByObject($scope.membersListPush, 'UserId', obj.UserId)
                                    if (index >= 0) {
                                        $scope.membersListPush.splice(index, 1);
                                    }
                                }

                            });
                        });
                        $('#chk_om' + $scope.membersList[i].UserId).prop('checked', false);
                        $('#chk_om' + $scope.membersList[i].UserId).removeAttr('checked');
                    }
                }
            };

            var setDueDateAndAmount = function () {
                var billDueDates = $scope._currentMembershipData.BillDueDates;
                if (billDueDates) {
                    $scope._listOfDueDateAndAmount = [];
                    //var list = JSON.parse(billDueDates);
                    angular.forEach(billDueDates, function (item, key) {
                        var model = {
                            'BillDueDate': item.BillDueDate,
                            'InstallmentAmount': parseFloat(item.MembershipFee)
                        };
                        $scope._listOfDueDateAndAmount.push(model);
                    });
                }
            };

            $scope.getTotalInstallment = function (totalInstallment, val) {
                $scope._listOfDueDateAndAmount = [];
                var _perInstallment = (parseFloat($scope._memReg.TotalAmt) / parseInt(totalInstallment));
                var installmentAmt = $filter('number')(parseFloat(_perInstallment), 2).replace(',', '');

                for (var i = 1; i <= totalInstallment; i++) {
                    var d = new Date();

                    if (i == 1) {
                        d = moment($scope._memReg.EffectiveFromDate).add(7, 'days').format("MM/DD/YYYY");
                    }

                    if (totalInstallment == 2) {
                        if (i == 2) {
                            d = moment($scope._memReg.EffectiveFromDate).add(6, 'months').format("MM/DD/YYYY");
                            d = moment(d).add(7, 'days').format("MM/DD/YYYY");
                        }
                    }

                    if (totalInstallment == 3) {

                        if (i == 2) {
                            d = moment($scope._memReg.EffectiveFromDate).add(4, 'months').format("MM/DD/YYYY");
                            d = moment(d).add(7, 'days').format("MM/DD/YYYY");
                        }

                        if (i == 3) {
                            d = moment($scope._memReg.EffectiveFromDate).add(8, 'months').format("MM/DD/YYYY");
                            d = moment(d).add(7, 'days').format("MM/DD/YYYY");
                        }

                    }

                    if (totalInstallment == 4) {

                        if (i == 2) {
                            d = moment($scope._memReg.EffectiveFromDate).add(3, 'months').format("MM/DD/YYYY");
                            d = moment(d).add(7, 'days').format("MM/DD/YYYY");
                        }

                        if (i == 3) {
                            d = moment($scope._memReg.EffectiveFromDate).add(6, 'months').format("MM/DD/YYYY");
                            d = moment(d).add(7, 'days').format("MM/DD/YYYY");
                        }

                        if (i == 4) {
                            d = moment($scope._memReg.EffectiveFromDate).add(9, 'months').format("MM/DD/YYYY");
                            d = moment(d).add(7, 'days').format("MM/DD/YYYY");
                        }
                    }
                    var model = {
                        'BillDueDate': d,
                        'InstallmentAmount': parseFloat(installmentAmt)
                    };
                    $scope._listOfDueDateAndAmount.push(model);
                }
            };

            $scope.getPerInstallmentFee = function () {
                if ($scope._formState == "edit") {
                    if ($scope._memReg.NumberOfInstallment > 1) {
                        if (isEditCalled == 0) {
                            setDueDateAndAmount();
                        }
                    } else {
                        isEditCalled = 1;
                        $scope._memReg.NumberOfInstallment = 2;
                        $scope.getTotalInstallment(2);
                    }

                } else {
                    $scope._memReg.NumberOfInstallment = 2;
                    $scope.getTotalInstallment(2);
                }
            };
            $scope.resetPerInstallmentFee = function () {
                $scope._listOfDueDateAndAmount = [];
            };

            $scope.checkboxChecked = function (item, isTrue) {
                if (isTrue) {
                    $scope.membersListPush.push({ UserId: item.UserId, Name: item.PlayerName, index: item.UserId });
                }
                else {
                    var index = global.getMatchedIndexByObject($scope.membersListPush, 'UserId', item.UserId)
                    if (index >= 0) {
                        $scope.membersListPush.splice(index, 1);
                        $('#chk_om' + item.UserId).prop('checked', false);
                    }
                }
            };
            $scope.removeMembers = function (item) {
                $scope.membersIdList = [];
                var index = global.getMatchedIndexByObject($scope.membersListPush, 'UserId', item.UserId)
                if (index >= 0) {
                    $scope.membersListPush.splice(index, 1);
                    $('#chk_om' + item.UserId).prop('checked', false);
                }
                angular.forEach($scope.membersListPush, function (obj, key) {
                    $scope.membersIdList.push(obj.UserId)
                });
            };
            $scope.saveAllMembers = function () {
                $scope.membersIdList = [];
                angular.forEach($scope.membersListPush, function (obj, key) {
					$scope.membersIdList.push(obj.UserId);
                });
                angular.copy($scope.membersListPush, $scope.orginalMembersNameList);
                global.slideModalShow('#orgMemberSelectSlider', '.page-header', 'M');
                $('#orgMemberSelectSlider.popupSlide').attr('size', '');
            };

            $scope._perInstallment = 0;
            $scope._showMessage = "";
            var _currentMemberShipFeeCategoryData = {};

            $scope.onChangeFeeCategory = function () {
                _currentMemberShipFeeCategoryData = {};
                var id = $scope._memReg.OrgMemberShipFeeCategoryId,
                    typeId = $scope._memReg.MembershipTypeId,
                    amtField = typeId == 2 ? 'YearlyBaseAmount' : 'MonthlyBaseAmount';

                if (!id || !typeId) {
                    return;
                }
                $scope._memReg.MembershipFee = global.getMatchedPropertyByProperty($scope._memFeeCategoryList, 'OrgMemberShipFeeCategoryId', id, amtField);
                _currentMemberShipFeeCategoryData = global.getMatchedPropertyByProperty($scope._memFeeCategoryList, 'OrgMemberShipFeeCategoryId', id);

                $scope._calcTotalAmt();
                if (!$scope._memReg.OrgMembershipRegistrationId) {
                    $scope._memReg.EffectiveToDate = moment($scope._memReg.EffectiveFromDate).add(1, "years").format("MM/DD/YYYY");
                }
            }

            $scope._calcTotalAmt = function () {
                var memFee = $scope._memReg.MembershipFee || 0,
                    disAmt = $scope._memReg.DiscountAmt || 0,
                    totalAmt = 0;

                if (memFee <= 0) {
                    $scope._memReg.MembershipFee = 0;
                    $scope._memReg.DiscountAmt = 0.00;
                    $scope._memReg.TotalAmt = 0;

                    $scope._memberBill.BillAmount = 0.00;
                    return;
                }
                if (disAmt > memFee) {
                    $scope._memReg.DiscountAmt = memFee > 0 ? $filter('number')(memFee, 2) : 0.00;
                    $scope._memReg.TotalAmt = 0;
                    return;
                }
                totalAmt = memFee - disAmt;
                $scope._memReg.TotalAmt = totalAmt;
                $scope._memberBill.BillAmount = $scope._memReg.TotalAmt;

                $scope.findOutTrCCFeeAmoutBasicOnSetting(_currentMemberShipFeeCategoryData.TCandCCPaidByPlayer);
                $scope.getTotalInstallment($scope._memReg.NumberOfInstallment);
            };

            $scope.findOutTrCCFeeAmoutBasicOnSetting = function (isTrCC) {

                $scope._memFeeCategory.TCandCCPaidByPlayer = isTrCC;
                getTransactionFeeSetting();

                var mainFee = 0.00;
                mainFee = $scope._memReg.TotalAmt;

                if (mainFee > 0) {

                    var transactionFees = false;
                    var creditCardFees = false;

                    $scope._membershipFeeSummary.OrgReceives = mainFee;
                    $scope._memFeeCategory.FeeAmount = mainFee;

                    if ($scope._memFeeCategory.TCandCCPaidByPlayer) {
                        transactionFees = true;
                        creditCardFees = true;
                    } else {
                        transactionFees = false;
                        creditCardFees = false;
                    }

                    if (orgTrFeeSetting.length) {
                        var a = orgTrFeeSetting.filter(function (p) { return mainFee > p.UptoCost });
                        var len = a.length;
                        if (orgTrFeeSetting.length === a.length) len = len - 1;
                        $scope._membershipFeeSummary.TrFee = parseFloat(orgTrFeeSetting[len].TransactionFee);
                    }
                    else {
                        $scope._membershipFeeSummary.TrFee = 0.00;
                    }

                    var tempTransactionFee = $scope._membershipFeeSummary.TrFee;
                    if (transactionFees !== true) {
                        tempTransactionFee = 0.00;
                    }
                    $scope._membershipFeeSummary.CrFee = parseFloat((mainFee + tempTransactionFee) * 3.5 / 100) + 0.30;

                    if (creditCardFees == true) {
                        $scope._memFeeCategory.FeeAmount = $scope._memFeeCategory.FeeAmount + Math.round($scope._membershipFeeSummary.CrFee * 100) / 100;
                    }
                    else {
                        $scope._membershipFeeSummary.OrgReceives = $scope._membershipFeeSummary.OrgReceives - Math.round($scope._membershipFeeSummary.CrFee * 100) / 100;
                    }

                    if (transactionFees == true) {
                        $scope._memFeeCategory.FeeAmount = $scope._memFeeCategory.FeeAmount + Math.round($scope._membershipFeeSummary.TrFee * 100) / 100;
                    }
                    else {
                        $scope._membershipFeeSummary.OrgReceives = $scope._membershipFeeSummary.OrgReceives - Math.round($scope._membershipFeeSummary.TrFee * 100) / 100;
                    }
                }
                else {


                    $scope._membershipFeeSummary.OrgReceives = 0.00;
                    $scope._memFeeCategory.FeeAmount = 0.00;


                }

            };



            $scope._registerMember = function () {

                var _orgMembershipRegistrationSave = function (model) {

                    API.post("/OrgMembership/OrgMembershipRegistrationSave", JSON.stringify(model)).then(function (data) {
                        global.slideModalShow('#orgMembershipRegisterSlider', '.page-header', 'S');
                        if (model.OrgMembershipRegistrationId) {
                            var params = {
                                FeeCategoryId: model.OrgMemberShipFeeCategoryId
                            };
                        }
                        if (callBackParentFunction) {
                            callBackParentFunction();
                        }

                        $scope.isAutoCancel = false;
                        initMemRegistrationModel();
                        isEditCalled = 0;
                        try {
                            $rootScope.refreshGridRecallMembership();
                        } catch (e) {
                            console.log(e);
                        }
                    });
                };

                var model = {
                    OrgMembershipRegistrationId: $scope._memReg.OrgMembershipRegistrationId || 0,
                    OrgMemberShipFeeCategoryId: $scope._memReg.OrgMemberShipFeeCategoryId || null,
                    MembershipTypeId: $scope._memReg.MembershipTypeId,
                    MembershipFee: $scope._memReg.MembershipFee,
                    DiscountAmt: $scope._memReg.DiscountAmt,
                    TotalAmt: $scope._memReg.TotalAmt,
                    EffectiveFromDate: $scope._memReg.EffectiveFromDate,
                    EffectiveToDate: $scope._memReg.EffectiveToDate,
                    UserIds: "",
                    OrgId: $scope._memReg.OrgId,
                    AutoCancelMembership: $scope.isAutoCancel,
                    Notify: false,
                    NumberOfInstallment: ($scope._memReg.MembershipTypeId == 2) ? 1 : null,
                    BillDueDates: $scope._listOfDueDateAndAmount,
                    TCandCCPaidByPlayer: $scope._memFeeCategory.TCandCCPaidByPlayer,
                    GenerateNextBillOnSetByCoach: $scope._memReg.GenerateNextBillOnSetByCoach
                };

                var userIdArray = [];
                angular.forEach($scope.membersListPush, function (obj, key) {
                    userIdArray.push(obj.UserId);
                });
                model.UserIds = userIdArray.toString();

                if ($scope._memReg.MembershipTypeId == 2 && $scope._memReg.IsSplitAmount == true) {
                    model.NumberOfInstallment = $scope._memReg.NumberOfInstallment;
                    var totalInstallmentAmt = 0.0;
                    if ($scope._listOfDueDateAndAmount.length > 0) {
                        for (var i = 0; i < $scope._listOfDueDateAndAmount.length; i++) {
                            totalInstallmentAmt += parseFloat($scope._listOfDueDateAndAmount[i].InstallmentAmount);
                        }
                        totalInstallmentAmt = $filter('number')(parseFloat(totalInstallmentAmt), 2).replace(',', '');
                    }

                    var totalAmt = $filter('number')(parseFloat($scope._memReg.TotalAmt), 2).replace(',', '');

                    totalInstallmentAmt = Math.round(totalInstallmentAmt * 100) / 100;
                    totalAmt = Math.round(totalAmt * 100) / 100;

                    //if (parseFloat(totalInstallmentAmt) > parseFloat(totalAmt)) {
                    //    alert('Installment amount is not allow greater than total amount.');
                    //    return;
                    //}

                } else {
                    model.BillDueDates = [];
                }

                if (model.UserIds) {
                    dialogService.showDialog('Notification Confirmation', 'Do you want to send notification for players?')
                        .then(function () {
                            model.Notify = true;
                            _orgMembershipRegistrationSave(model);
                            alert("NOTE: The system will generate bill from next month only. Coach should manually generate prorate bill.");
                        }, function () {
                            model.Notify = false;
                                _orgMembershipRegistrationSave(model);
                                alert("NOTE: The system will generate bill from next month only. Coach should manually generate prorate bill.");

                        });
                } else {
                    _orgMembershipRegistrationSave(model);
                    alert("NOTE: The system will generate bill from next month only. Coach should manually generate prorate bill.");
                }

            };


            $scope.orgPlayerCoachSearch = function () {
                var grid = $("#orgPlayerMemberGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };

            function fn_DateCompare(DateA, DateB) {
                var a = new Date(DateA);
                var b = new Date(DateB);
                var msDateA = Date.UTC(a.getFullYear(), a.getMonth() + 1, a.getDate());
                var msDateB = Date.UTC(b.getFullYear(), b.getMonth() + 1, b.getDate());

                if (parseFloat(msDateA) < parseFloat(msDateB))
                    return -1;  // lt
                else if (parseFloat(msDateA) == parseFloat(msDateB))
                    return 0;  // eq
                else if (parseFloat(msDateA) > parseFloat(msDateB))
                    return 1;  // gt
                else
                    return null;  // error
            };
            $scope._totalMonth = '';
            $scope.getDates = function (date1, date2) {
                isModelValid = true;
                var result = fn_DateCompare(date1, date2);
                if (result == 1) {
                    //alert('Membership end date must be greater then membership begin date');
                    isModelValid = false;
                }
                var arrayD1 = date1.split('/');
                var arrayD2 = date2.split('/');
                if (isModelValid) {
                    $scope._totalMonth = monthDiff(
                        new Date(arrayD1[2], arrayD1[0], arrayD1[1]),
                        new Date(arrayD2[2], arrayD2[0], arrayD2[1])
                    );
                }
            };

            $scope._currentCancelMemberData = {
                UserFullName: '',
                CancelFromDate: '',
                OrgMembershipRegistrationId: '',
                IsRemoveBills: true,
                PendingBillAmount: 0.00
            };

            $scope.cancelMemberShip = function (item) {

                $scope._currentCancelMemberData.IsRemoveBills = true;
                $scope._currentCancelMemberData.CancelFromDate = moment(new Date().toString()).format("MM/DD/YYYY");
                $scope._currentCancelMemberData.UserFullName = item.UserFullName;
                $scope._currentCancelMemberData.OrgMembershipRegistrationId = item.OrgMembershipRegistrationId;
                $scope._currentCancelMemberData.PendingBillAmount = 0;

                global.slideModalShow('#CancelMembershipSlider', '.page-header', 'S');
            };

            $scope._saveDataCancelMembership = function () {
                var objSaveModel = {};
                objSaveModel.OrgMembershipRegistrationId = $scope._currentCancelMemberData.OrgMembershipRegistrationId;
                objSaveModel.DiscontinueFrom = $scope._currentCancelMemberData.CancelFromDate;
                API.post('/OrgMembership/OrgMemberShipCancel', objSaveModel).then(function (data) {
                    if (callBackParentFunction) {
                        callBackParentFunction();
                    }
                    $scope.GetOrgMembershipDetailById();
                    $scope.CancelMembershipSliderCloseBtn();
                    $scope.orgMembershipRegisterSliderCloseBtn();
                    try {
                        $rootScope.refreshGridRecallMembership();
                    } catch (e) {
                        console.log(e);
                    }

                });
            };


            $scope.resumeMemberShip = function (orgMembershipRegistrationId) {
                API.get('/OrgMembership/OrgMemberShipResume/' + orgMembershipRegistrationId).then(function (data) {
                    if (callBackParentFunction) {
                        callBackParentFunction();
                    }
                    $scope.GetOrgMembershipDetailById();
                    try {
                        $rootScope.refreshGridRecallMembership();
                    } catch (e) {
                        console.log(e);
                    }
                });
            };

            $scope.CancelMembershipSliderCloseBtn = function () {
                global.slideModalShow('#CancelMembershipSlider', '.page-header', 'S');
                $('#CancelMembershipSlider.popupSlide').attr('size', '');
            };
            $scope.CancelMembershipSliderCompExp = function () {
                global.slideModalMinMax('#CancelMembershipSlider', '.page-header', 'S');
            };


            //Update Next Invoice Date
            $scope._updateNextInvoiceDate = {
                UserFullName: '',
                OrgMembershipRegistrationId: '',
                GenerateNextBillOn: '',
                InfoMessage: ''
            };

            $scope.updateNextInvoiceDate = function (item) {
                $scope._updateNextInvoiceDate.GenerateNextBillOn = item.GenerateNextBillOn;
                $scope._updateNextInvoiceDate.UserFullName = item.UserFullName;
                $scope._updateNextInvoiceDate.OrgMembershipRegistrationId = item.OrgMembershipRegistrationId;
                $scope._updateNextInvoiceDate.InfoMessage = item.InfoMessage;

                global.slideModalShow('#updateNextInvoiceDateSlider', '.page-header', 'S');
            };

            $scope.updateNextInvoiceDateSliderCloseBtn = function () {
                global.slideModalShow('#updateNextInvoiceDateSlider', '.page-header', 'S');
                $('#updateNextInvoiceDateSlider.popupSlide').attr('size', '');
            };
            //$scope.updateNextInvoiceDateSliderCompExp = function () {
            //    global.slideModalMinMax('#updateNextInvoiceDateSlider', '.page-header', 'S');
            //};

            $scope._saveNextInvoiceDateUpdate = function () {
                var objSaveModel = {};
                objSaveModel.OrgMembershipRegistrationId = $scope._updateNextInvoiceDate.OrgMembershipRegistrationId;
                objSaveModel.GenerateNextBillOn = $scope._updateNextInvoiceDate.GenerateNextBillOn;
                API.post('/OrgMembership/OrgMemberShipUpdateInvoiceDate', objSaveModel).then(function (data) {
                    if (callBackParentFunction) {
                        callBackParentFunction();
                    }
                    $scope.GetOrgMembershipDetailById();
                    $scope.updateNextInvoiceDateSliderCloseBtn();
                    try {
                        $rootScope.refreshGridRecallMembership();
                    } catch (e) {
                        console.log(e);
                    }

                });
            };

        }]);

    module.controller('OrgMemberListViewCtrl', ['$scope', 'API', 'dialogService',
        function ($scope, API, dialogService) {

            var _orgId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== '0') {
                _orgId = localStorage._OrgId;
            }

            $scope.orgGroupMemberListInView = [];
            $scope._routeParams = {};

            $scope._currentCancelMemberData = {};

            $scope.todayDate = new Date();


            $scope.defaultUserImage = baseURL + "/Content/assets/images/ppn/user.jpg";

            function dateCheck(from, to, check) {
                var fDate, lDate, cDate;
                fDate = Date.parse(from);
                lDate = Date.parse(to);
                cDate = Date.parse(check);

                if ((cDate <= lDate && cDate >= fDate)) {
                    return true;
                }
                return false;
            }

   //         var getGroupMemberList = function (orgGroupId) {
   //             $scope.filterOptions = {
   //                 OrganizationId: _orgId,
   //                 OrgMemberShipFeeCategoryId: $scope._routeParams.FeeCategoryId,
   //                 ShowAll: 1
   //             };
   //             API.getWithParams('/OrgMembership/GetOrgMembershipList', $scope.filterOptions, true).then(function (data) {
   //                 if (data.Data) {
   //                     $scope.orgGroupMemberListInView = data.Data.OrgMemberList;
   //                     var currentDate = moment(new Date().toString()).format("MM/DD/YYYY");
   //                     for (var i = 0; i < $scope.orgGroupMemberListInView.length; i++) {
   //                         var bD = moment.utc($scope.orgGroupMemberListInView[i].EffectiveDate.toString()).format("MM/DD/YYYY");
   //                         var eD = moment.utc($scope.orgGroupMemberListInView[i].EffectiveToDate.toString()).format("MM/DD/YYYY");
   //                         var r = dateCheck(bD, eD, currentDate);
   //                         //console.log(r);
   //                         if (r) {
   //                             $scope.orgGroupMemberListInView[i].Status = 'Active';
   //                         } else {
   //                             $scope.orgGroupMemberListInView[i].Status = 'Inactive';
   //                         }
   //                     }
   //                 }
   //             });
			//};


			setTimeout(function () {
				$scope.OrgMemberListGridGridOptions = {
					dataSource: {
						schema: {
							data: function (data) {
								return data["OrgMemberList"] || [];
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
									OrgMemberShipFeeCategoryId: $scope._routeParams.FeeCategoryId,
									PageNumber: e.data.page,
									PageSize: e.data.pageSize,
									ShowAll: 0,
                                    SearchText: $scope.playerName
								};

								API.getWithParams('/OrgMembership/GetOrgMembershipList', $scope.filterOptions, true).then(function (data) {
									if (data !== undefined && data !== null) {
										var currentDate = moment(new Date().toString()).format("MM/DD/YYYY");
										for (var i = 0; i < data.Data.OrgMemberList.length; i++) {
											var bD = moment.utc(data.Data.OrgMemberList[i].EffectiveDate.toString()).format("MM/DD/YYYY");
                                            var eD = moment.utc(data.Data.OrgMemberList[i].EffectiveToDate.toString()).format("MM/DD/YYYY");

                                            //below two date formats are used for comparing Active only - it has no other use
                                            var endDateForChecking = moment.utc(data.Data.OrgMemberList[i].EffectiveToDate.toString()).format("YYYY-MM-DD");
                                            var currentDateForChecking = moment(new Date().toString()).format("YYYY-MM-DD");


                                            var r = dateCheck(bD, eD, currentDate);
                                            if (data.Data.OrgMemberList[i].IsSuspended == true) {
                                                data.Data.OrgMemberList[i].Status = 'Suspended';
                                                data.Data.OrgMemberList[i].GenerateNextBillOn = 'No invoice date';
                                            }
                                            else if (r) {
                                                data.Data.OrgMemberList[i].Status = 'Active';
                                            } else if (endDateForChecking < currentDateForChecking ) {
                                                data.Data.OrgMemberList[i].Status = 'Active';
                                            }
                                            else if (bD > currentDate) {
                                                data.Data.OrgMemberList[i].Status = 'Will be Active from ' + bD;
                                            }
                                            else {
                                                data.Data.OrgMemberList[i].Status = 'Inactive';
											}
										}
										e.success(data["Data"]);
									}
									else {
										e.success({ "Pagination": { TotalRecords: 0 }, "OrgMemberList": [] });
									}
								}, function (err) {
									console.log(err);
									e.success({ "Pagination": { TotalRecords: 0 }, "OrgMemberList": [] });
								});
							}
						},
						pageSize: 50,
						serverPaging: true,
						serverSorting: true
					},
					rowTemplate: kendo.template($("#OrgMemberListGridTemplate").html()),
					sortable: true,
					pageable: {
						pageSize: 50,
						pageSizes: [50, 100, 150, 200],
						refresh: true,
						messages: {
							itemsPerPage: ""
						}
					},
					columns: [
						{
							title: "Image",
							field: "Image",
							width: 60
						}, {
							title: "Name",
							field: "Name",
							width: 120,
						},
						{
							title: "Total Fee",
							field: "TotalAmt",
							width: 60,
							headerTemplate: '<span kendo-tooltip k-content="\'Total Fee\'">Total Fee</span>'
						},
						{
							title: "Membership Begin Date",
							field: "EffectiveDate",
							width: 80,
							headerTemplate: '<span kendo-tooltip k-content="\'Membership Begin Date\'">Membership Begin Date</span>'

						},
						{
							title: "Membership End Date",
							field: "EffectiveToDate",
							width: 80,
							headerTemplate: '<span kendo-tooltip k-content="\'Membership End Date\'">Membership End Date</span>'
						},
						{
							title: "Next Invoice Date",
							field: "GenerateNextBillOn",
							width: 80,
							headerTemplate: '<span kendo-tooltip k-content="\'Next Invoice Date\'">Next Invoice Date</span>'
						},
						{
							title: "Status",
							field: "Status",
							width: 70
						},
						{
							title: "Action",
							field: "",
							width: 130
						}
					]
				};

			}, 1000);


            var callBackFunction = function () {
				var grid = $("#OrgMemberListGrid").data("kendoGrid");
				grid.dataSource.page(1);
               // getGroupMemberList();
            };

            $scope.GetOrgMembershipListRecall = function () {
                callBackFunction();
            };

            var callBackGridFunction = null;

            $scope.$on("OpenOrgMemberListSlider", function (event, data, callGridFunction) {

                callBackGridFunction = callGridFunction;
                $scope.playerName = "";
                $scope._routeParams = {};
                if (data) {
                    $scope._routeParams = data;
					//	getGroupMemberList();
					var grid = $("#OrgMemberListGrid").data("kendoGrid");
					grid.dataSource.page(1);
                    global.slideModalShow('#orgMemberViewSlider', '.page-header', 'M');
                }
                else {
                    $scope.orgGroupMemberListInView = [];
                }
            });

            $scope._editMembershipRegistration = function (item) {

                //global.slideModalShow('#orgMembershipRegisterSlider', '.page-header', 'M');
                $scope.$broadcast("OrgMembershipRegistrationForm", item, callBackFunction);
            };

            $scope._deleteMembershipRegistration = function (item) {

                dialogService.showDialog('Delete Confirmation', 'Do you want to remove this member from this category?')
                    .then(function () {
                        //return;
                        API.delete("/OrgMembership/OrgMembershipDelete/" + item.OrgMembershipRegistrationId).then(function (data) {
							//getGroupMemberList();

							var grid = $("#OrgMemberListGrid").data("kendoGrid");
							grid.dataSource.page(1);
                        });
                    });
            };

            $scope._suspendMembershipRegistration = function (regId, suspendFlag) {
                var objSaveModel = {};
                objSaveModel.OrgMembershipRegistrationId = regId;
                objSaveModel.IsSuspended = suspendFlag;

                var mytext = '';
                if (suspendFlag == true)
                    mytext = 'Are you sure want to suspend?';
                else if (suspendFlag == false)
                    mytext = 'Are you sure to remove suspension? </br></br><strong>Note: Update Next Invoice Date by clicking on Edit button to generate invoices in future.</strong>';

                dialogService.showDialog('Confirmation', mytext)
                    .then(function () {
                        //return;
                        API.post('/OrgMembership/OrgMembershipSuspend', objSaveModel).then(function (data) {
                            //getGroupMemberList();

                            var grid = $("#OrgMemberListGrid").data("kendoGrid");
                            grid.dataSource.page(1);
                        });
                    });
            };

            $scope._currentCancelMemberData = {
                UserFullName: '',
                CancelFromDate: '',
                OrgMembershipRegistrationId: '',
                IsRemoveBills: true,
                PendingBillAmount: 0.00
            };

            $scope._cancelMembership = function (item) {
                $scope._currentCancelMemberData.IsRemoveBills = true;
                $scope._currentCancelMemberData.CancelFromDate = moment(new Date().toString()).format("MM/DD/YYYY");
                $scope._currentCancelMemberData.UserFullName = item.UserFullName;
                $scope._currentCancelMemberData.OrgMembershipRegistrationId = item.OrgMembershipRegistrationId;
                $scope._currentCancelMemberData.PendingBillAmount = 0;

                alert('called');

                dialogService.showDialog('Cancel Confirmation', 'Are you sure want to cancel membership of "' + item.UserFullName + '"?')
                    .then(function () {
                        global.slideModalShow('#CancelMembershipSlider', '.page-header', 'S');
                    });
            };

            $scope._saveDataCancelMembership = function () {
                var objSaveModel = {};
                objSaveModel.OrgMembershipRegistrationId = $scope._currentCancelMemberData.OrgMembershipRegistrationId;
                objSaveModel.DiscontinueFrom = $scope._currentCancelMemberData.CancelFromDate;
                objSaveModel.IsRemoveBills = $scope._currentCancelMemberData.IsRemoveBills;
                //if (moment(new Date().toString()).format('MM/DD/YYYY') == moment($scope._currentCancelMemberData.CancelFromDate.toString()).format('MM/DD/YYYY')) {
                //    objSaveModel.DiscontinueFrom = '';
                //}
                API.post('/OrgMembership/OrgMemberShipCancel', objSaveModel).then(function (data) {
                   // getGroupMemberList();
					var grid = $("#OrgMemberListGrid").data("kendoGrid");
					grid.dataSource.page(1);
                });
            };

            $scope._openRegisterMemberForm = function (currentFeeCategory) {

                $scope.$broadcast("OrgMembershipRegistrationForm", currentFeeCategory, callBackFunction);
            }

            $scope.orgMemberViewSliderCloseBtn = function () {

                if (callBackGridFunction) {
                    callBackGridFunction();
                }
                global.slideModalShow('#orgMemberViewSlider', '.page-header', 'M');
                $('#orgMemberViewSlider.popupSlide').attr('size', '');
            };
            $scope.orgMemberViewSliderCompExp = function () {
                global.slideModalMinMax('#orgMemberViewSlider', '.page-header', 'M');
            };

            $scope.CancelMembershipSliderCloseBtn = function () {
                global.slideModalShow('#CancelMembershipSlider', '.page-header', 'S');
                $('#CancelMembershipSlider.popupSlide').attr('size', '');
            };
            $scope.CancelMembershipSliderCompExp = function () {
                global.slideModalMinMax('#CancelMembershipSlider', '.page-header', 'S');
            };

        }]);


})(angular.module('AdminCoachModuleSPA'));