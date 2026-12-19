
(function (module) {

    
    module.controller("OrgKpmCtrl", ['$scope', 'API', '$rootScope', 'localStorageService', 'CommonLookupService',
        function ($scope, API, $rootScope, localStorageService, CommonLookupService) {

        window.document.title = "KPM Settings";

        var _myUserId = localStorageService.UserId;
        var _orgId = localStorageService.getOrgId();
        var _seasonId = localStorageService.getSeasonId();
        $scope.defaultUserImage = baseURL + "/Content/assets/images/ppn/user.jpg";

        var _sportsID = 0;
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = localStorage._OrgSportsId;
        }
        $scope._sportsName = '';
        if (localStorage._OrgSportsName) {
            $scope._sportsName = localStorage._OrgSportsName;
        }

        $scope._selectedActivity = {};

        $scope._selectedActivityName = '';
        $scope._newKpm = {};
        $scope.sportsList = [];
        $scope._lookup = {
            KpmTypeList: [],
            SportsList: [],
            ActivityCategoryList: [],
            ActivityList: [],
            BioCategoryList: [],
            StatTypeList: [],
            GameStatList: []
        };
        $scope._lookups = {};
        $scope.kpmTypeText = '';

        var initNewKpm = function () {
            $scope._newKpm = {
                KpmId: 0,
                KpmName: '',
                KpmTypeId: '',
                SportsId: 0,
                ActivityCategoryId: '',
                StatsTypeId: 0,
                ActivityId: 0,
                BioCategoryId: 0,
                GameStatsId: 0,
                OwnerOrganizationId: 0,
                IsActive: true
            };
        };
        initNewKpm();

        $scope.getActivityName = function (item) {
            if ($scope._newKpm.KpmId > 0) {
                return;
            }
            $scope._newKpm.KpmName = '';
            var name = global.getMatchedPropertyByProperty($scope._lookup.ActivityList, 'PBActivityId', item, 'ActivityName');
            $scope._newKpm.KpmName = name;
        };

        $scope.getGameStateName = function (Id) {
            if ($scope._newKpm.KpmId > 0) {
                return;
            }
            $scope._newKpm.KpmName = '';
            var name = global.getMatchedPropertyByProperty($scope._lookup.GameStatList, 'Id', Id, 'Value');
            $scope._newKpm.KpmName = name;
        };

        $scope.getBioCategoryName = function (Id) {
            if ($scope._newKpm.KpmId > 0) {
                return;
            }
            $scope._newKpm.KpmName = '';
            var name = global.getMatchedPropertyByProperty($scope._lookup.BioCategoryList, 'Id', Id, 'Value');
            $scope._newKpm.KpmName = name;
        };

        var getKpmTypeLookup = function () {
            API.get('/CommonLookup/GetGeneralLookupJSON/KPMTYPE').then(function (data) {
                if (data && data.KPMTYPE) {
                    $scope._lookup.KpmTypeList = data.KPMTYPE;
                }
            });
        };

        $scope._getSelectedActivityName = function (item) {
            $scope._selectedActivity = {};
            $scope._selectedActivity = item;
            if (item) {

                if ($scope._lookup.KpmTypeList) {
                    var id = global.getMatchedPropertyByProperty($scope._lookup.KpmTypeList, 'Value', item.ActivityTypeLookUp, 'Id');
                    $scope._newKpm.KpmTypeId = id;
                }
                $scope._newKpm.ActivityId = item.PBActivityId;
                $scope.getActivityName($scope._newKpm.ActivityId);
              
                if (item.ActivityTypeLookUp == 'Exercise' || item.ActivityTypeLookUp == 'Drill') {
                    getKpmLookups('ACTIVITYCATEGORYLIST');
                    $scope.kpmTypeText = item.ActivityTypeLookUp;
                }

                var txtKpmType = global.getMatchedPropertyByProperty($scope._lookup.KpmTypeList, 'Id', $scope._newKpm.KpmTypeId, 'Value');
                $scope.kpmTypeText = txtKpmType || '';

                if (txtKpmType === 'Exercise' || txtKpmType === 'Drill') {
                    getKpmLookups('ACTIVITYCATEGORYLIST');
                }
            }
        };


        var getKpmLookups = function (lookupFor, subTypeId) {
            
            var params = {
                KpmTypeId: $scope._newKpm.KpmTypeId || 0,
                SportsId: _sportsID,
                KpmSubTypeId: subTypeId || 0
            };

            API.getWithParams('/Kpm/GetKpmLookup/' + lookupFor, params).then(function (data) {
                //console.log(JSON.stringify(data.Data));
                if (data.Data) {
                    if (lookupFor === 'ACTIVITYCATEGORYLIST') {
                        $scope._lookup.ActivityCategoryList = data.Data['ACTIVITYCATEGORYLIST'];
                    }
                    else if (lookupFor === 'STATTYPELIST') {
                        $scope._lookup.StatTypeList = data.Data['STATTYPELIST'];
                    }
                    else if (lookupFor === 'GAMESTATLIST') {
                        $scope._lookup.GameStatList = data.Data['GAMESTATLIST'];
                    }
                    else if (lookupFor === 'BIOCATEGORYLIST') {
                        $scope._lookup.BioCategoryList = data.Data['BIOCATEGORYLIST'];
                    }
                    else if (lookupFor === 'ALL') {
                        $scope._lookup.ActivityCategoryList = data.Data['ACTIVITYCATEGORYLIST'];
                        $scope._lookup.StatTypeList = data.Data['STATTYPELIST'];
                        $scope._lookup.GameStatList = data.Data['GAMESTATLIST'];
                        $scope._lookup.BioCategoryList = data.Data['BIOCATEGORYLIST'];
                    }
                }
            });
        };

        var getSportsList = function (isInit) {
            API.get("/SportsType").then(function (data) {
                if (data) {
                    $scope._lookup.SportsList = data;
                    if (isInit) {
                        $scope._newKpm.SportsTypeId = ($scope._lookup.SportsList.length > 0) ? $scope._lookup.SportsList[0].Id : 0;
                    };
                }
            });
        };

        var getActivityCategoryByType = function () {
            //API.get('/Ddl/GetActivityCategories/' + PBTemplateCategoryId + '/' + PBActivityTypeId + '/' + sportsId).then(function (data) {
            API.get('/Ddl/GetActivityCategories/1/1/0').then(function (data) {
                if (data !== null) {
                    $scope._lookup.ActivityCategoryList = data;
                }
            });
        };

        var getActivityList = function (isInit) {
            var params = {
                organizationId: _orgId,
                sportsId: _sportsID
            };

            API.getWithParams('/activitybuilder/KPMActivity', params).then(function (data) {

                if (data['Data']['Activity'] && data['Data']['Activity'].length) {
                    $scope._lookup.ActivityList = data['Data']['Activity'];
                    if (isInit) {
                        $scope._newKpm.KpmOf = $scope._lookup.ActivityList[0].PBActivityId;
                    }
                }
            });
        };

        getKpmTypeLookup();
        getSportsList();
        getActivityList(false);

        $scope.onKpmTypeChange = function () {

            var txtKpmType = global.getMatchedPropertyByProperty($scope._lookup.KpmTypeList, 'Id', $scope._newKpm.KpmTypeId, 'Value');
            $scope.kpmTypeText = txtKpmType || '';

            if (txtKpmType === 'Exercise' || txtKpmType === 'Drill') {
                getKpmLookups('ACTIVITYCATEGORYLIST');

            }
            else if (txtKpmType == 'Stats') {
                getKpmLookups('STATTYPELIST');

            }
            else if (txtKpmType === 'Biometrics') {
                getKpmLookups('BIOCATEGORYLIST');

            }

            if (!$scope._newKpm.KpmId) {
                $scope._newKpm.KpmName = '';

                if (txtKpmType === 'Exercise' || txtKpmType === 'Drill') {
                    $scope.getActivityName($scope._newKpm.ActivityId);
                }

                if (txtKpmType == 'Stats') {
                    $scope._newKpm.StatsTypeId = '';
                    $scope._newKpm.GameStatsId = '';
                }

                if (txtKpmType === 'Biometrics') {
                    $scope._newKpm.BioCategoryId = '';
                }
            }

        };

        $scope.onSportsChange = function () {
            if ($scope.kpmTypeText === 'Stats') {
                getKpmLookups('STATTYPELIST');
            }
        };

        $scope.onStatTypeChange = function () {
            if ($scope._newKpm.StatsTypeId) {
                getKpmLookups('GAMESTATLIST', $scope._newKpm.StatsTypeId);
            }
            else {
                $scope._lookup.GameStatList = [];
            }
        };

        var mapKpmEditModel = function () {
            var kpmTypeName = $scope._newKpm.KpmTypeName;
            if (kpmTypeName === 'Exercise' || kpmTypeName === 'Drill') {
                $scope._newKpm.ActivityCategoryId = $scope._newKpm.KpmSubTypeId;
                $scope._newKpm.ActivityId = $scope._newKpm.KpmOf;
            }
            else if (kpmTypeName === 'Biometrics') {
                $scope._newKpm.BioCategoryId = $scope._newKpm.KpmOf;
            }
            else if (kpmTypeName === 'Stats') {
                $scope._newKpm.StatsTypeId = $scope._newKpm.KpmSubTypeId;
                $scope._newKpm.GameStatsId = $scope._newKpm.KpmOf;
            }
        };

        var getKpmSaveModel = function () {

            var inviteeList = [];
            if ($scope.recipientListPush && $scope.recipientListPush.length > 0) {
                angular.forEach($scope.recipientListPush, function (item, index) {
                    inviteeList.push(item.Id); //22:P
                });
            }

            var kpmModel = {
                KpmId: $scope._newKpm.KpmId,
                KpmName: $scope._newKpm.KpmName,
                KpmTypeId: $scope._newKpm.KpmTypeId,
                SportsId: 0,
                KpmSubTypeId: 0,
                KpmOf: 0,
                OwnerOrganizationId: _orgId,
                IsActive: true,
                KpmInviteeList: inviteeList
            };

            if ($scope.kpmTypeText === 'Exercise' || $scope.kpmTypeText === 'Drill') {
                kpmModel.SportsId = _sportsID;
                kpmModel.KpmSubTypeId = $scope._newKpm.ActivityCategoryId;
                kpmModel.KpmOf = $scope._newKpm.ActivityId;
            }
            else if ($scope.kpmTypeText === 'Biometrics') {
                kpmModel.KpmSubTypeId = 0;
                kpmModel.SportsId = '';
                kpmModel.KpmOf = $scope._newKpm.BioCategoryId;
            }
            else if ($scope.kpmTypeText === 'Stats') {
                kpmModel.SportsId = _sportsID;
                kpmModel.KpmSubTypeId = $scope._newKpm.StatsTypeId;
                kpmModel.KpmOf = $scope._newKpm.GameStatsId;
            }
            return kpmModel;
        }

        $scope.kpmGrid_kOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["Kpm"];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords || 0;
                    }
                },
                transport: {
                    read: function (e) {
                        //var dir = "";
                        //var field = "";
                        //if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                        //    field = e.data.sort[0].field;
                        //    dir = e.data.sort[0].dir;
                        //}
                        var filterOptions = {
                            PageNumber: e.data.page,
                            PageSize: e.data.pageSize,
                            OwnerOrganizationId: _orgId,
                            OwnerUserId: _myUserId,
                            KpmName: '',
                            SportsId: _sportsID
                        };

                        API.getWithParams('/Kpm/GetOrgKpmList', filterOptions).then(function (data) {
                            e.success(data["Data"]);
                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#kpmRowTemplate").html()),
            sortable: true,
            pageable: {
                pageSize: 20,
                //pageSizes: [20, 50, 100],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },
            columns: [{
                title: "KPM Name",
                field: "KpmName",
                width: 200
            }, {
                title: "KPM Type",
                field: "KpmTypeName",
                width: 120
            }, {
                title: "Kpm Category",
                field: "KpmSubTypeName",
                width: 120
            }, {
                title: "KPM",
                field: "KpmOfName",
                width: 180
            }, {
                title: "KPM Players",
                field: "AssignedPlayer",
                width: 180
            }, {
                title: "Actions",
                width: 180
            }]
        };

        $scope.addKpm = function () {
            initNewKpm();
            clearFunction();
            global.slideModalShow('#kpmSlider', '.page-header', 'S');
        };

        $scope._editKpm = function (kpm) {

            $scope._newKpm = angular.copy(kpm, $scope._newKpm);
            $scope.recipientListPush = [];

            API.get('/Kpm/GetOrgKpmDetail/' + kpm.KpmId).then(function (data) {
                if (data.Data) {
                    kpm.KPMInvitees = data.Data;
                }
                else {
                    kpm.KPMInvitees = "";
                }
                
                if (kpm.KPMInvitees) {
                    // var str = '[{ "InviteeType": "I", "InviteeCode": 162 }, { "InviteeType": "I", "InviteeCode": 888 }]';
                    var kpmInviteeList = kpm.KPMInvitees;
                    for (var i = 0; i < kpmInviteeList.length; i++) {
                        $scope.recipientListPush.push({
                            Id: kpmInviteeList[i].InviteeCode + ":" + kpmInviteeList[i].InviteeType,
                            Value: kpmInviteeList[i].FullName
                        });
                    }
                }
            });            

            mapKpmEditModel();
            $scope.onKpmTypeChange();
            $scope.onSportsChange();
            $scope.onStatTypeChange();
            global.slideModalShow('#kpmSlider', '.page-header', 'S');
        };

        $scope._saveKpm = function () {
            var kpmModel = getKpmSaveModel();
            API.post('/Kpm/SaveOrgKpm', JSON.stringify(kpmModel)).then(function (res) {
                initNewKpm();
                global.slideModalShow('#kpmSlider', '.page-header', 'S');
                $scope.kpmGrid.dataSource.read();
            });
        };

        $scope._deleteKpm = function (id) {
            if (id) {
                if (confirm('Do you want to delete?')) {
                    API.delete('/Kpm/DeleteKpm/' + id).then(function (res) {
                        $scope.kpmGrid.dataSource.read();
                    });
                }
            }
        };
                
        //Slider
        $("#kpmSliderCloseBtn").click(function (e) {
            global.slideModalShow('#kpmSlider', '.page-header', 'S');
        });
        $('#kpmSliderCompExp').click(function () {
            global.slideModalMinMax('#kpmSlider', '.page-header', 'S');
        });

        //org players
        var clearFunction = function () {
            $scope.recipientFilter = {
                Name: '',
                Type: '',
                GradYears: [],
                AgeGroupIds: [],//($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
                CurrentSeasonOnly: true,
                DobStart: '',
                DobEnd: '',
                contractStatusByName: ''
            };
            $('#graduationYearId').val('');
            $('#playerAndTeamNameId').val('');
            $('#chk_pAll').prop('checked', false);
            $('#chk_pAll').removeAttr('checked');
            $scope.recipientListPush = [];
            $scope.recipientList = [];
            $scope.orginalRecipientNameList = [];
            $scope.isDateOfBirth = false;

        };
        clearFunction();

        setTimeout(function () {


            $scope.recipient_kOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {

                            if (data["TeamAndIndividuals"]) {
                                $scope.recipientList = [];
                                var checkListCount = 0;
                                var dataList = data["TeamAndIndividuals"];
                                angular.forEach($scope.recipientListPush, function (obj, key) {
                                    angular.forEach(dataList, function (dObj, key) {
                                        if (obj.Id === dObj.Id) {
                                            dObj.IsChecked = true;
                                            checkListCount = checkListCount + 1;
                                        }

                                    });
                                });

                                if (dataList.length === checkListCount) {
                                    $('#chk_pAll').prop('checked', true);
                                }
                                else {
                                    $('#chk_pAll').prop('checked', false);
                                }
                                $scope.recipientList = dataList;
                                return data["TeamAndIndividuals"] || [];

                            } else {

                                if (data["AdhocPlayers"]) {


                                    $scope.recipientList = [];
                                    var checkListCount = 0;
                                    var dataList = data["AdhocPlayers"];
                                    angular.forEach($scope.recipientListPush, function (obj, key) {
                                        angular.forEach(dataList, function (dObj, key) {
                                            if (obj.Id === dObj.Id) {
                                                dObj.IsChecked = true;
                                                checkListCount = checkListCount + 1;
                                            }

                                        });
                                    });

                                    if (dataList.length === checkListCount) {
                                        $('#chk_pAll').prop('checked', true);
                                    }
                                    else {
                                        $('#chk_pAll').prop('checked', false);
                                    }
                                    $scope.recipientList = dataList;
                                    return data["AdhocPlayers"] || [];
                                }
                                else {
                                    return [];
                                }
                            }

                        },
                        total: function (data) {
                            if (data && data["Pagination"]) {
                                return data["Pagination"].TotalRecords || 0;
                            } else {

                                return 0;
                            }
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
                            var filterOptions = {};
                            if ($scope.isDateOfBirth) {
                                filterOptions = {
                                    OrgId: _orgId,
                                    Page: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SeasonId: _seasonId,
                                    BirthDateFrom: $scope.recipientFilter.DobStart ? $scope.recipientFilter.DobStart : '',
                                    BirthDateTo: $scope.recipientFilter.DobEnd ? $scope.recipientFilter.DobEnd : '',
                                    FromCurrentSeasonOnly: $scope.recipientFilter.CurrentSeasonOnly
                                };
                            }
                            else {
                                filterOptions = {
                                    OrgId: _orgId,
                                    Page: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SeasonId: _seasonId,
                                    SearchText: $scope.recipientFilter.Name ? $scope.recipientFilter.Name : '',
                                    AgeGroupIdArray: $scope.recipientFilter.AgeGroupIds ? $scope.recipientFilter.AgeGroupIds.toString() : '',
                                    GraduationYearArray: $scope.recipientFilter.GradYears ? $scope.recipientFilter.GradYears.toString() : '',
                                    Type: $scope.recipientFilter.Type ? $scope.recipientFilter.Type : '',
                                    FromCurrentSeasonOnly: $scope.recipientFilter.CurrentSeasonOnly
                                    //PositionArray: $scope.recipientFilter.positionIds ? $scope.recipientFilter.positionIds.toString() : ''
                                };
                            }

                            
                                if ($scope.filterByContractStatus) {

                                    var filterOptionsByContractStauts = {
                                        ContractStatusId: $scope.contractStatusId,
                                        OrgId: _orgId,
                                        SearchText: $scope.recipientFilter.contractStatusByName
                                    };

                                    API.getWithParams('/Message/GetPlayersByFiltering', filterOptionsByContractStauts).then(function (data) {

                                        if (data !== undefined && data !== null) {

                                            angular.forEach(data["Data"].AdhocPlayers, function (item, index) {
                                                try {
                                                    item.UserId = item.Id.slice(0, item.Id.indexOf(':'));
                                                    item.UserType = "P";
                                                } catch (e) {
                                                    console.log(e);
                                                }

                                            });

                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                        }

                                    }, function (err) {
                                        console.log(err);
                                        e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                    });

                                } else {

                                    API.getWithParams('/Message/GetTeamAndIndividualWithFilter', filterOptions).then(function (data) {

                                        if (data !== undefined && data !== null) {

                                            angular.forEach(data["Data"].TeamAndIndividuals, function (item, index) {
                                                try {
                                                    item.UserId = item.Id.slice(0, item.Id.indexOf(':'));
                                                } catch (e) {
                                                    console.log(e);
                                                }

                                            });

                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                        }

                                    }, function (err) {
                                        console.log(err);
                                        e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                    });
                                }
                           
                        }
                    },
                    pageSize: 50,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#recipientListTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 50,
                    pageSizes: [20, 50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                    {
                        headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_pAll' ng-click='selectAllRecipient()'/><label class='k-checkbox-label'for='chk_pAll'></label> ",
                        width: "5%"
                    },
                    {
                        title: "Name",
                        field: "FullName",
                        width: "45%"
                    }, {
                        title: "Date Of Birth",
                        field: "DateOfBirth",
                        width: "20%"
                    },
                    {
                        title: "Status",
                        field: "StatusName",
                        width: "10%"
                    },
                    {
                        title: "Graduation Year",
                        field: "GraduationYear",
                        width: "15%"
                    },

                    {
                        title: "Type",
                        field: "UserType",
                        width: "10%"
                    }
                ],
            };
        }, 999);
        
        $scope.contractStatusList = [];
        $scope.contractStatusId = 0;

        $scope.gradYearLookup = CommonLookupService.gradYearLookupForMessage();

        var getContractStatusList = function () {
            API.get('/Scheduler/GetContractStatus/evaluation').then(function (data) {
                $scope.contractStatusList = data;
                $scope.contractStatusId = global.getMatchedPropertyByProperty($scope.contractStatusList, 'Value', 'Offer', 'Id');
            });
        };
        getContractStatusList();

        var getPositionList = function () {
            API.get("/SportsType/GetSportPositions/" + _sportsID).then(function (data) {
                $scope.positionList = data;
            });
        }; getPositionList();

        $scope.searchByContractStatus = function () {
            try {
                $("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
            } catch (e) {
                console.log(e);
            }
        };

        $scope.getfilterByContractStatusModl = function (filterByContractStatus) {

            if (filterByContractStatus) {
                $scope.filterByContractStatus = filterByContractStatus;
                try {

                    $("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
                }
                catch (e) {

                    console.log(e);
                }

            } else {
                $scope.filterByContractStatus = filterByContractStatus;
                try {
                    $("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
                } catch (e) {
                    console.log(e);
                }
            }

        };
        
        $scope.setInitialStat = function () {
            uncheckAllRecipient();
        };

        $scope.OpenAddRecipientSlider = function () {
            //clearFunction();
            $scope.searchByRecipientName();
            global.slideModalShow('#KpmMemberSelectSlider', '.page-header', 'L');
        };

        $scope.selectAllRecipient = function () {

            var len = $scope.recipientList.length;

            if ($('#chk_pAll').prop('checked') == true) {
                for (var i = 0; i < len; i++) {
                    if (!global.getMatchedCountByProperty($scope.recipientListPush, 'Id', $scope.recipientList[i].Id)) {
                        $scope.recipientListPush.push({ Id: $scope.recipientList[i].Id, Value: $scope.recipientList[i].FullName, index: $scope.recipientList[i].Id.split(":").join('') });
                        $('#recipient' + $scope.recipientList[i].Id.split(":").join('')).prop('checked', true);
                    }
                }
            }
            else {
                for (var i = 0; i < len; i++) {

                    angular.forEach($scope.recipientListPush, function (obj, key) {
                        angular.forEach($scope.recipientList, function (dObj, key) {
                            if (obj.Id === dObj.Id) {
                                var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', obj.Id)
                                if (index >= 0) {
                                    $scope.recipientListPush.splice(index, 1);
                                }
                            }

                        });
                    });

                    $('#recipient' + $scope.recipientList[i].Id.split(":").join('')).prop('checked', false);
                    $('#recipient' + $scope.recipientList[i].Id.split(":").join('')).removeAttr('checked');
                    //$scope.invitessListPush = [];
                }
            }
        };


        var uncheckAllRecipient = function () {

            angular.forEach($scope.recipientListPush, function (item, key) {

                $('#recipient' + item.Id.split(":").join('')).removeAttr('checked');

            });

            $scope.recipientListPush = [];
            $scope.orginalRecipientNameList = [];
        };

        $scope.checkboxChecked = function (item, isTrue) {

            var checkBoxid = item.Id.split(":").join('');

            if (isTrue) {
                $scope.recipientListPush.push({ Id: item.Id, Value: item.FullName, index: checkBoxid });
            }
            else {
                var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', item.Id)
                if (index >= 0) {
                    $scope.recipientListPush.splice(index, 1);
                }
            }
        };
        $scope.IsRemoveItem = false;
        $scope.removeRecipient = function (item) {
            $scope.recipientIdList = [];
            var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', item.Id)
            if (index >= 0) {
                $scope.recipientListPush.splice(index, 1);
                $('#recipient' + item.index).prop('checked', false);
            }
            angular.forEach($scope.recipientListPush, function (obj, key) {
                $scope.recipientIdList.push(obj.Id)
            });

            $scope.IsRemoveItem = false;
        };

        $scope.saveAllRecipient = function () {
            //add Invitees data in orginal invitees list here//     
            $scope.recipientIdList = [];
            angular.forEach($scope.recipientListPush, function (obj, key) {
                $scope.recipientIdList.push(obj.Id)
            });
            angular.copy($scope.recipientListPush, $scope.orginalRecipientNameList);
            var configs = {
                'z-index': '10080'
            };
            setTimeout(function () {
                global.slideModalShow('#KpmMemberSelectSlider', '.page-header', 'L', configs);
            }, 500);


        };

        $scope.recipientInMessageCloseBtn = function () {

            try {

                angular.copy($scope.orginalRecipientNameList, $scope.recipientListPush);
                var configs = {
                    'z-index': '10080'
                };

                angular.forEach($scope.recipientList, function (item, key) {
                    $('#recipient' + item.Id.split(":").join('')).removeAttr('checked');
                });
                global.slideModalShow('#KpmMemberSelectSlider', '.page-header', 'L', configs);
            }
            catch (e) {
                global.slideModalShow('#KpmMemberSelectSlider', '.page-header', 'L', configs);
            }
        };

        var getAgeGroup = function () {
            API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
                var length = data["AGEGROUP"].length;
                var objAgeGroup = {};
                var ageGroupList = data["AGEGROUP"];
                for (var i = 0; i < length; i++) {
                    if (ageGroupList[i].Value == "All Ages") {
                        objAgeGroup = ageGroupList[i];
                        ageGroupList.splice(i, 1)
                        ageGroupList.unshift(objAgeGroup);
                    }
                }
                $scope.ageLevelList = ageGroupList;
                $scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
            });

        }; getAgeGroup();

        $scope.searchByRecipientName = function (isDateOfBirth) {
            try {
                $scope.isDateOfBirth = isDateOfBirth;
                $("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
            } catch (e) {

            }
            
        };

        $scope.getGroupMemberListView = function (item) {
            var orgGroupId = item.UserId;
            $scope.$broadcast("OpenGroupMemberListSlider", { OrgGroupId: orgGroupId, OrgGroupName: item.FullName });
        };

        $scope.kpmPlayerList = [];
        $scope.getKpmPlayers = function (kpm) {
            var filterOptions = {
                Page: 1,
                PageSize: 20,
                KpmId: kpm.KpmId,
                ShowAll: true
            };

            API.getWithParams('/Kpm/GetOrgKpmPlayerList', filterOptions).then(function (data) {
                $scope.kpmPlayerList = data.Data.KpmPlayers;
                global.slideModalShow('#KpmPlayerListSlider', '.page-header', 'M');
            });
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));