
(function (module) {

    module.controller('LicenseViewCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', '$templateCache', '$route',
    function ($scope, API, $compile, $location, $timeout, $templateCache, $route) {
        
        document.title = "License";

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== "0") {
            _orgId = parseInt(localStorage._OrgId);
        }
        var _userType = "";
        if (localStorage._UserType) {
            _userType = localStorage._UserType;
        }

        var dateToday = moment().format("MM/DD/YYYY");

        $scope._newLicense = {};
        var resetLicense = function () {
            $scope._newLicense = {
                OrganizationId: _orgId,
                OrgLicenseId: 0,
                LicenseTypeId: 0,
                LicenseSubTypeId: 0,
                NoOfPlayers: 1,
                NoOfPlayerLicense: 0,
                EffectiveFromDate: dateToday,
                EffectiveToDate: "",
                TotalPeriodInMonth: 1,
                IsUsedAsTrial: 0
            };
            $scope._netCost = 0;
        }
        resetLicense();
        $scope.isEnterprise = false;

        $scope.showUseAsTrial = false;
        $scope.trialDays = 0;
        try {
            var orgObj = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, null);
            if (orgObj && orgObj.HasLicenseAlready == 0) {
                $scope.showUseAsTrial = true;
                $scope.trialDays = orgObj.TrialRemainingDays ? orgObj.TrialRemainingDays : 0;
            }
        } catch (e) {

        }

        $scope._selectedLicense = {};
        $scope._licenseTypeLookup = [];
        $scope._licenseSubTypeLookup = [];
        $scope.isRenew = false;

        // manipulate objects/array from API to get the nested format needed in view
        var combineLicenseDetails = function () {
            
            try {
                
                var tempFeatures = [], tempSubType = {}, tempSubTypeId = 0, tempLicenseType = null;
                for (var i = 0; i < $scope._licenseDetail.LicenseTypeDetailViewModel.length; i++) {
                    $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseFeatures = [];
                    $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeName = "";
                    $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeName = "";
                    $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeLookupName = "";

                    tempSubTypeId = $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeId;
                    tempLicenseType = global.getMatchedPropertyByProperty($scope._licenseDetail.LicenseTypeViewModel, "LicenseTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeId, null);

                    if (tempLicenseType !== null) {
                        $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeName = tempLicenseType.LicenseTypeName;
                        $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeLookupName = tempLicenseType.LookupName;
                    }

                    if (tempSubTypeId > 0) {
                        tempSubType = global.getMatchedPropertyByProperty($scope._licenseDetail.LicenseSubTypeViewModel, "LicenseSubTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeId, null);
                        if (tempSubType !== null) {
                            $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeName = tempSubType.LicenseSubTypeName;
                        }
                        else {
                            $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeName = "";
                        }
                    }
                    else {
                        $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeName = "";
                    }
                    
                    tempFeatures = global.getMatchedListByProperty($scope._licenseDetail.LicenseFeatures, "LicenseTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseTypeId);

                    if (tempFeatures !== null) {                        
                        tempFeatures = global.getMatchedListByProperty(tempFeatures, "LicenseSubTypeId", $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseSubTypeId);
                        if (tempFeatures !== null) {
                            for (var j = 0; j < tempFeatures.length; j++) {
                                $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseFeatures.push(tempFeatures[j].FeatureName);
                            }
                        }
                        else {
                            $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseFeatures = [];
                        }
                    }
                    else {
                        $scope._licenseDetail.LicenseTypeDetailViewModel[i].LicenseFeatures = [];
                    }
                }

            } catch (e) {
                console.log(e);
            }
        }

        var selectPackage = function (init) {
            
            if (init) {
                var tempLicenseTypeId = $scope._licenseTypeLookup[0].LicenseTypeId;
                var tempLicenseSubTypeList = global.getMatchedListByProperty($scope._licenseDetail.LicenseTypeDetailViewModel, "LicenseTypeId", tempLicenseTypeId);
                
                if (tempLicenseSubTypeList !== null) {
                    $scope._selectedLicense = tempLicenseSubTypeList[0];// compare lookup name
                    $scope._newLicense.LicenseTypeId = tempLicenseTypeId;
                    $scope._newLicense.LicenseSubTypeId = $scope._selectedLicense.LicenseSubTypeId;
                    $scope.switchLicenseType(tempLicenseTypeId);
                }
                else {
                    $scope._selectedLicense = {};
                }
            }
            else {
                var tempLicenseSubTypeList = global.getMatchedListByProperty($scope._licenseDetail.LicenseTypeDetailViewModel, "LicenseTypeId", $scope._newLicense.LicenseTypeId);
                
                if (tempLicenseSubTypeList !== null) {
                    $scope._selectedLicense = global.getMatchedPropertyByProperty(tempLicenseSubTypeList, "LicenseSubTypeId", $scope._newLicense.LicenseSubTypeId, null);
                    $scope.switchLicenseType($scope._newLicense.LicenseTypeId);
                }
                else {
                    $scope._selectedLicense = {};
                }

            }
        }

        var getLicenseDescription = function () {
            API.get("/License/GetLicenseDescriptions/" + _userType).then(function (data) {
                if (data && data.Data) {
                    $scope._licenseDetail = data.Data;

                    $scope._licenseTypeLookup = [];
                    //$scope._licenseTypeLookup = $scope._licenseDetail.LicenseTypeViewModel;

                    var tempLicenseTypeLookup = $scope._licenseDetail.LicenseTypeViewModel;

                    for (var i = 0; i < tempLicenseTypeLookup.length; i++) {
                        if (tempLicenseTypeLookup[i].LookupName !== 'enterprise') {
                            $scope._licenseTypeLookup.push(tempLicenseTypeLookup[i]);
                        }
                    }

                    combineLicenseDetails();
                    
                    if ($scope.isRenew === true) {
                        selectPackage(false);
                        // set min date to end of active license
                        $("#EffectiveFromDate").data("kendoDatePicker").min($scope._newLicense.EffectiveFromDate);
                        //$scope._onSelectPlan($scope._newLicense.LicenseTypeId, $scope._newLicense.LicenseSubTypeId);
                    }
                    else {
                        selectPackage(true);
                        //$scope._newLicense.LicenseTypeId = $scope._selectedLicense.LicenseTypeId;
                        //$scope._newLicense.LicenseSubTypeId = $scope._selectedLicense.LicenseSubTypeId;
                    }
                    $scope.calculateNetAmount();
                }
            });
        }
        
        $scope.$on('ViewLicensePlans', function (event, params) {
            //console.log(params);
            $scope._selectedLicense = {};
            $scope._newLicense.OrgLicenseId = 0;
            $scope._newLicense.LicenseTypeId = 0;
            $scope._newLicense.LicenseSubTypeId = 0;

            if (params.OrgLicenseId && params.LicenseTypeId) {
                $scope._newLicense.EffectiveFromDate = moment.utc(kendo.date.addDays(new Date(params.EffectiveToDate), 1)).format("MM/DD/YYYY");
                //$scope.isRenew = true;
            }
            else {
                $scope._newLicense.EffectiveFromDate = dateToday;
                $scope.isRenew = false;
            }
            
            global.slideModalShow('#licenseSlider', '.page-header', 'L');
            getLicenseDescription();
        });
        
        $scope.switchLicenseType = function (licenseTypeId) {
            
            if (!licenseTypeId) {
                $scope._newLicense.LicenseSubTypeId = 0;
                $scope._newLicense.NoOfPlayers = 1;
                $scope._newLicense.NoOfPlayerLicense = 0;
                $scope._newLicense.EffectiveFromDate = dateToday;
                $scope._newLicense.EffectiveToDate = "";
                $scope._newLicense.TotalPeriodInMonth = 1;
                $scope._netCost = 0;
                $scope._licenseSubTypeLookup = [];
                return;
            }

            var tempSubTypeList = global.getMatchedListByProperty($scope._licenseDetail.LicenseTypeDetailViewModel, "LicenseTypeId", $scope._selectedLicense.LicenseTypeId);

            if (tempSubTypeList !== null) {
                $scope._licenseSubTypeLookup = tempSubTypeList;
            }
            else {
                $scope._licenseSubTypeLookup = [];
            }

        }

        $scope.switchLicenseSubType = function (licenseSubTypeId) {
            if (!licenseSubTypeId) {
                $scope._newLicense.NoOfPlayers = 1;
                $scope._newLicense.NoOfPlayerLicense = 0;
                $scope._newLicense.EffectiveFromDate = dateToday;
                $scope._newLicense.EffectiveToDate = "";
                $scope._newLicense.TotalPeriodInMonth = 1;
                $scope._netCost = 0;
                return;
            }

            selectPackage(false);
            $scope.calculateNetAmount();
            
        }

        $scope._netCost = 0;
        $scope._playerCost = 0;
        $scope._playerLicenseCost = 0;
        $scope._additionalCost = 0;

        $scope.calculateNetAmount = function () {
            //console.log($scope._selectedLicense);

            var license = $scope._selectedLicense;
            console.log(license);
            if (!license.LicenseTypeId || !license.LicenseSubTypeId) {
                $scope._netCost = 0;
                return;
            }

            var basePrice = license.BasePrice || 70;
            var additionalPrice = license.PricePerAdditionPlayer || 2;
            var playerLicenseRate = license.PlayerLicenseRate || 2;
            
            var maxPlayer = license.MaxPlayerAllowed;

            $scope._playerCost = basePrice;

            if ($scope._newLicense.NoOfPlayers > maxPlayer) {
                $scope._playerCost += (additionalPrice * ($scope._newLicense.NoOfPlayers - maxPlayer));
            }
            
            var tempCost = additionalPrice * $scope._newLicense.NoOfPlayers;//$scope._playerCost;

            //if ($scope._selectedLicense.LicenseTypeLookupName === 'enterprise') {
            //    $scope._playerLicenseCost = (playerLicenseRate * $scope._newLicense.NoOfPlayerLicense);
            //    tempCost += $scope._playerLicenseCost;
            //}

            if ($scope._newLicense.TotalPeriodInMonth) {
                $scope._netCost = tempCost * $scope._newLicense.TotalPeriodInMonth;
            }
            else {
                $scope._netCost = 0;
            }

        }

        var updateRolesStorage = function () {
            API.get('/organization/GetCurrentUserRoles').then(function (data) {
                if (data.Data && data.Data['ROLELIST']) {
                    localStorage['_Roles'] = JSON.stringify(data.Data);
                }
            });
        }

        $scope.saveOrgLicense = function () {

            var saveObj = {
                OrganizationId: $scope._newLicense.OrganizationId,
                OrgLicenseId: $scope._newLicense.OrgLicenseId,
                OrgLicenseDtlId: 0,
                LicenseTypeId: $scope._newLicense.LicenseTypeId,
                LicenseSubTypeId: $scope._newLicense.LicenseSubTypeId,
                NumberOfPlayers: $scope._newLicense.NoOfPlayers,
                NumberOfPlayerLicense: $scope._newLicense.NoOfPlayerLicense,
                EffectiveFromDate: $scope._newLicense.EffectiveFromDate,
                EffectiveToDate: $scope._newLicense.EffectiveToDate,
                TotalPeriodInMonth: $scope._newLicense.TotalPeriodInMonth,
                LicensePrice: $scope._netCost,
                IsUsedAsTrial: ($scope._newLicense.IsUsedAsTrial == 1) ? true : false,
                ActionType: ($scope.isRenew === true) ? "RENEW" : "INSERT"
            };

            API.post("/License/SaveOrgLicense", JSON.stringify(saveObj)).then(function () {
                global.slideModalShow('#licenseSlider', '.page-header', 'L');
                //$scope.$emit('ReloadOrgLicenseList');
                updateRolesStorage();
                //reload angular route only, not a whole page reload
                $templateCache.remove($route.current.templateUrl);
                $route.reload();
            });
        }
        
        $scope._onSelectPlan = function (licenseTypeId, licenseSubTypeId) {
            
            $scope._newLicense.LicenseTypeId = licenseTypeId;
            $scope._newLicense.LicenseSubTypeId = licenseSubTypeId;            

            //$scope._selectedLicense.SelectedSubType = global.getMatchedPropertyByProperty($scope._selectedLicense.SubTypes, "LicenseSubTypeId", licenseSubTypeId, null);
            
        }

        $scope.handleTrialCase = function () {
            if ($scope._newLicense.IsUsedAsTrial == 1) {
                $scope._newLicense.EffectiveFromDate = dateToday;
                $scope._newLicense.NoOfPlayers = 20;
                $scope._newLicense.TotalPeriodInMonth = 1;
                $scope._netCost = 0;
            }
            else {
                $scope.calculateNetAmount();
            }
        }

        $scope.licenseSliderCompExp = function () {
            global.slideModalMinMax('#licenseSlider', '.page-header', 'L');
        }

        $scope.licenseSliderCloseBtn = function () {
            global.slideModalShow('#licenseSlider', '.page-header', 'L');
            //sliderReset();

            //slideAnimate('prev');

        }


    }]);

    module.controller('OrgLicenseCtrl', ['$scope', 'API', '$compile', '$location',
    function ($scope, API, $compile, $location) {

        document.title = 'My License';
        var _orgId = 0;
        $scope._orgName = "";
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
            $scope._orgName = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles)["ROLELIST"], "OrganizationId", _orgId, "OrganizationName");
        }

        $scope._orgLicenseDetails = [];
        $scope.licenseHistoryList = [];

        $scope._orgActiveLicense = null;
        $scope._noLicenseText = "";
        $scope._dueNotice = null;

        var getOrgActiveLicense = function () {
            API.get("/License/OrganizationActiveLicense/" + _orgId).then(function (data) {
                if (data.Data) {
                    $scope._orgActiveLicense = data.Data;
                }
                else {
                    $scope._noLicenseText = "NO LICENSE";
                }
            });
        }
        getOrgActiveLicense();

        var getDueBill = function () {
            API.get('/License/OrgLicenseDueBillSummeryGet/' + _orgId).then(function (data) {
                if (data.Data) {
                    $scope._dueNotice = data.Data;
                }
                else {
                    $scope._dueNotice = null;
                }
            });
        }

        //getDueBill();
        
        $scope.addLicense = function () {
            $scope.$broadcast('ViewLicensePlans', {});
        }

        $scope.changeLicensePlan = function () {
            $scope.$broadcast('ViewLicensePlans', $scope._orgActiveLicense);
        }

        $scope.mapLicense = function () {
            $scope.$broadcast('ViewOrgPlayerLicenseMapList', $scope._orgActiveLicense);
        };

        $scope.enterpriseLicenseForm = function () {
            global.slideModalShow('#enterpriseContactFormSlider', '.page-header', 'S');
        }

        $scope.paymentOptions = function () {
            alert("Please contact PPN administrator for payment options.");
            //global.slideModalShow("#creditCardInfoSlider", '.page-header', 'S');
        };

        $scope.$on('ReloadOrgLicenseList', function (event, params) {
            try {
                $scope.licenseHistoryGrid.dataSource.read();
            } catch (e) {
                console.log(e);
            }
        });



    }]);

    module.controller('OrgLicenseMapCtrl', ['$scope', 'API', '$compile', '$location', '$timeout',
    function ($scope, API, $compile, $location, $timeout) {

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }

        $scope.activeOrgLicense = null;
        $scope.orgPlayerLicenseList = [];
        $scope._searchPlayerName = "";
        $scope._activeTabMapOrgPlayers = 'assign';
        var checkedAssignPlayers = [];
        var checkedTerminatePlayers = [];

        var createOrgPlayerLicenseMapGrid = function () {
            var html = '<div class="maingrid" id="orgPlayerLicenseMapGrid" options="orgPlayerLicenseMap_kOptions" kendo-grid="orgPlayerLicenseMapGrid" k-ng-delay="orgPlayerLicenseMap_kOptions.dataSource"></div>';

            var elem = $("#orgPlayerLicenseMapGridWrap");
            elem.html('').append(html);
            $compile(elem.contents())($scope);
        }

        $scope.orgPlayerLicenseMap_kOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        $scope.orgPlayerLicenseList = data.OrgLicenseForPlayer;
                        return data["OrgLicenseForPlayer"] || [];
                    },
                    total: function (data) {
                        return data["Pagination"] ? data["Pagination"].TotalRecords : 0;
                    }
                },
                transport: {
                    read: function (e) {

                        var dir = "";
                        var field = "";
                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }

                        var filterOptions = {
                            OrganizationId: _orgId,
                            PageNumber: e.data.page,
                            PageSize: e.data.pageSize,
                            ShowAll: 0,
                            SearchText: $scope._searchPlayerName || "",
                            Field: field,
                            Dir: dir
                        };

                        API.getWithParams('/License/OrgLicenseForPlayerGet', filterOptions).then(function (data) {
                            if (data && data.Data) {                                
                                e.success(data["Data"]);
                            }
                            else {
                                e.success({OrgLicenseForPlayer: [], Pagination: {TotalRecords: 0} });
                            }

                        }, function (err) {
                            e.success({ OrgLicenseForPlayer: [], Pagination: { TotalRecords: 0 } });
                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#orgPlayerLicenseMapGrid_RowTemplate").html()),
            sortable: true,
            pageable: {
                pageSize: 20,
                pageSizes: [20, 50, 100],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },
            columns: [{
                //headerTemplate: "<input type='checkbox' class='k-checkbox' id='chkAll_op' ng-click='selectAllOrgPlayers()' /><label class='k-checkbox-label' for='chkAll_op'></label>",
                width: "5%"
            }, {
                title: "Player Name",
                field: "PlayerName",
                width: "30%"
            }, {
                title: "Valid From",
                field: "EffectiveFromDate",
                width: "15%"
            }, {
                title: "Valid To",
                field: "EffectiveToDate",
                width: "15%"
            }, {
                title: "Remarks",
                field: "Remarks",
                width: "20%",
                sort: false
            }]
        };

        var createOrgPlayerLicenseTerminateGrid = function () {
            var html = '<div class="maingrid" options="orgPlayerLicenseTerminate_kOptions" kendo-grid="orgPlayerLicenseTerminateGrid" k-ng-delay="orgPlayerLicenseTerminate_kOptions.dataSource"></div>';

            var elem = $("#orgPlayerLicenseTerminateGridWrap");
            elem.html('').append(html);
            $compile(elem.contents())($scope);
        }

        $scope.reloadOrgPlayerLicenseMapList = function () {
            if ($scope._activeTabMapOrgPlayers === 'assign') {
                $scope.orgPlayerLicenseMapGrid.dataSource.read();
            }
            else if ($scope._activeTabMapOrgPlayers === 'terminate') {
                $scope.orgPlayerLicenseTerminateGrid.dataSource.read();
            }
        }

        $scope.orgPlayerLicenseTerminate_kOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        $scope.orgPlayerLicenseList = data.OrgLicenseForPlayer;
                        return data["OrgLicenseForPlayer"] || [];
                    },
                    total: function (data) {
                        return data["Pagination"] ? data["Pagination"].TotalRecords : 0;
                    }
                },
                transport: {
                    read: function (e) {

                        var dir = "";
                        var field = "";
                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }

                        var filterOptions = {
                            OrgLicenseId: $scope.activeOrgLicense.OrgLicenseId || 0,
                            PageNumber: e.data.page,
                            PageSize: e.data.pageSize,
                            ShowAll: 0,
                            SearchText: $scope._searchPlayerName || "",
                            Field: field,
                            Dir: dir
                        };

                        API.getWithParams('/License/OrgLicenseUsedActivePlayer', filterOptions).then(function (data) {
                            if (data && data.Data) {
                                e.success(data["Data"]);
                            }
                            else {
                                e.success({ OrgLicenseForPlayer: [], Pagination: { TotalRecords: 0 } });
                            }

                        }, function (err) {
                            e.success({ OrgLicenseForPlayer: [], Pagination: { TotalRecords: 0 } });
                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#orgPlayerLicenseTerminateGrid_RowTemplate").html()),
            sortable: true,
            pageable: {
                pageSize: 20,
                pageSizes: [20, 50, 100],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },
            columns: [{
                //headerTemplate: "<input type='checkbox' class='k-checkbox' id='chkAll_op' ng-click='selectAllOrgPlayers()' /><label class='k-checkbox-label' for='chkAll_op'></label>",
                width: "5%"
            }, {
                title: "Player Name",
                field: "PlayerName",
                width: "30%"
            }, {
                title: "Valid From",
                field: "EffectiveFromDate",
                width: "15%"
            }, {
                title: "Valid To",
                field: "EffectiveToDate",
                width: "15%"
            }, {
                title: "Remarks",
                field: "Remarks",
                width: "20%",
                sort: false
            }]
        };

        $scope.saveOrgPlayerLicenseMap = function () {
            
            if ($scope._activeTabMapOrgPlayers === 'assign') {

                //var orgLicenseForPlayerBulkUsers = [];
                //for (var i = 0; i < checkedAssignPlayers.length; i++) {
                //    orgLicenseForPlayerBulkUsers.push({
                //        UserId: checkedAssignPlayers[i].UserId,
                //        Remarks: checkedAssignPlayers[i].Remarks || "",
                //        OrgLicenseForPlayerId: checkedAssignPlayers[i].OrgLicenseForPlayerId || 0
                //    });
                //}

                var saveObj = {
                    Users: checkedAssignPlayers,
                    OrgLicenseId: $scope.activeOrgLicense.OrgLicenseId,
                    EffectiveFromDate: moment().format("MM/DD/YYYY"),
                    EffectiveToDate: ""
                };
                console.log(saveObj);
                //return;
                API.post("/License/OrgLicenseForPlayerIssueBulk", JSON.stringify(saveObj)).then(function (data) {
                    $scope.reloadOrgPlayerLicenseMapList();
                    checkedAssignPlayers = [];
                });

            }
            else if ($scope._activeTabMapOrgPlayers === 'terminate') {
                console.log("terminate state");
                //var orgLicenseForPlayerBulkUsers = [];
                //for (var i = 0; i < checkedTerminatePlayers.length; i++) {
                //    orgLicenseForPlayerBulkUsers.push({
                //        UserId: checkedTerminatePlayers[i].UserId,
                //        Remarks: checkedTerminatePlayers[i].Remarks || "",
                //        OrgLicenseForPlayerId: checkedTerminatePlayers[i].OrgLicenseForPlayerId || 0
                //    });
                //}

                var saveObj = {
                    Users: checkedTerminatePlayers,
                    OrgLicenseId: $scope.activeOrgLicense.OrgLicenseId || 0,
                    EffectiveFromDate: "",
                    EffectiveToDate: moment().format("MM/DD/YYYY")
                };
                console.log(saveObj);
                //return;
                API.post("/License/OrgLicenseForPlayerTerminateBulk", JSON.stringify(saveObj)).then(function (data) {
                    $scope.reloadOrgPlayerLicenseMapList();
                    checkedTerminatePlayers = [];
                });

            }

        }

        $scope.$on('ViewOrgPlayerLicenseMapList', function (event, params) {
            
            $timeout(function () {
                global.slideModalShow('#orgPlayerLicenseSlider', '.page-header', 'M');
            }, 500);

            try {
                //console.log(JSON.stringify(params));
                $scope.activeOrgLicense = params;
                createOrgPlayerLicenseMapGrid();
                createOrgPlayerLicenseTerminateGrid();
            } catch (e) {
                $scope.activeOrgLicense = {};
                console.log(e);
            }
        });

        $scope.orgPlayerLicenseSliderCompExp = function () {
            global.slideModalMinMax('#orgPlayerLicenseSlider', '.page-header', 'M');
        }

        $scope.orgPlayerLicenseSliderCloseBtn = function () {
            global.slideModalShow('#orgPlayerLicenseSlider', '.page-header', 'M');
        }

        $scope.clickhereTabAssign = function () {
            $scope._activeTabMapOrgPlayers = 'assign';
            $('.clickhereTabTerminateCont').hide();
            $(".clickhereTabAssignCont").show();
            $('.clickhereTabTerminate').removeClass('current');
            $('.clickhereTabAssign').addClass('current');
            $scope._searchPlayerName = "";
            $scope.reloadOrgPlayerLicenseMapList();
        };

        $scope.clickhereTabTerminate = function () {
            $scope._activeTabMapOrgPlayers = 'terminate';
            $('.clickhereTabAssignCont').hide();
            $(".clickhereTabTerminateCont").show();
            $('.clickhereTabAssign').removeClass('current');
            $('.clickhereTabTerminate').addClass('current');
            $scope._searchPlayerName = "";
            $scope.reloadOrgPlayerLicenseMapList();
        };

        $scope.onClickAssignPlayerCheckbox = function (player, checked) {
            if (checked == true) {
                checkedAssignPlayers.push({
                    UserId: player.UserId,
                    Remarks: player.Remarks || "",
                    OrgLicenseForPlayerId: player.OrgLicenseForPlayerId || 0
                });
            }
            else {
                var idx = global.getMatchedIndexByObject(checkedAssignPlayers, 'UserId', player.UserId);
                checkedAssignPlayers.splice(idx, 1);
            }
        }

        $scope.onClickTerminatePlayerCheckbox = function (player, checked) {
            if (checked == true) {
                checkedTerminatePlayers.push({
                    UserId: player.UserId,
                    Remarks: player.Remarks || "",
                    OrgLicenseForPlayerId: player.OrgLicenseForPlayerId || 0
                });
            }
            else {
                var idx = global.getMatchedIndexByObject(checkedTerminatePlayers, 'UserId', player.UserId);
                checkedTerminatePlayers.splice(idx, 1);
            }
        }

        $scope.setRemarksForPlayer = function (player) {
            var idx = -1;
            if ($scope._activeTabMapOrgPlayers === 'assign') {
                idx = global.getMatchedIndexByObject(checkedAssignPlayers, 'UserId', player.UserId);
                if (idx >= 0) {
                    checkedAssignPlayers[idx].Remarks = player.Remarks;
                }
            }
            else if ($scope._activeTabMapOrgPlayers === 'terminate') {
                idx = global.getMatchedIndexByObject(checkedTerminatePlayers, 'UserId', player.UserId);
                if (idx >= 0) {
                    checkedTerminatePlayers[idx].Remarks = player.Remarks;
                }
            }
        }

    }]);

    


})(angular.module('AdminCoachModuleSPA'));