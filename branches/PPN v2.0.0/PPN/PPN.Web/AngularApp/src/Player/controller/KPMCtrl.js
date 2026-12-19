
(function () {

    angular.module('PlayerModuleSPA')
        .controller("KPMCtrl", ['$scope', 'API', '$window', 'localStorageService', function ($scope, API, $window, localStorageService) {

            $window.document.title = "KPM Settings";

            var _isCoach = localStorage["_UserType"] === "Coach" ? true : false;
            var _isPlayer = localStorage["_UserType"] === "Player" ? true : false;

            var _sportsID = 0;
            if (_isCoach) {
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = localStorage._OrgSportsId;
                }
            }
            else if (_isPlayer) {
                if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                    _sportsID = localStorage._SelectedSportsId;
                }


            }
            $scope._sportsName = '';
            if (localStorage._SelectedSportsName) {
                $scope._sportsName = localStorage._SelectedSportsName;
            }

            $scope._selectedActivity = {};
            $scope._kpmActivityMeasuredData = {};
            $scope._kpmBoimatricMeasuredDate = [];
            $scope._kpmType = [];

            // if parent 
            if (localStorage._UserType) {
                $scope._userType = localStorage._UserType;
            }
            var _selectedChildUserId = 0;
            var _selectedSportsId = 0;
            var _isParent = false;
            if ($scope._userType === "Parent") {
                _isParent = true;
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
                _selectedSportsId = localStorage['_SelectedSportsId'];
            }
            // end if parent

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

                //if (lookupFor === 'STATTYPELIST') {
                //    $scope._lookup.StatTypeList = [];
                //    return;
                //}

                var params = {
                    KpmTypeId: $scope._newKpm.KpmTypeId || 0,
                    SportsId: _sportsID,
                    KpmSubTypeId: subTypeId || 0
                };
                if (_isParent)
                    params.SportsId = _selectedSportsId;

                API.getWithParams('/Kpm/GetKpmLookup/' + lookupFor, params).then(function (data) {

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

            var getBiometricsKpmReport = function (obj) {
                var year = (new Date()).getFullYear();
                var userId = (localStorage._UserType == "Parent") ? localStorage._SelectedChlidUserId : localStorage._UserId;
                API.get('/KPM/GetBiometricsKpmReports/'
                    + obj.KpmId + "/"
                    + year + "/"
                    + -1 + "/"
                    + userId).then(function (data) {

                        if (data.Data) {
                            $scope._kpmBoimatricMeasuredDate = data.Data;
                            global.slideModalShow('#kpmMeasurementDisplay', '.page-header', 'S');
                        } else {
                            $scope._kpmBoimatricMeasuredDate = [];
                        }

                    });
            };

            $scope._kpmActivityMeasuredData = [];
            $scope._kpmBoimatricMeasuredDate = [];
            var getActivityKpmReport = function (data) {

                var year = (new Date()).getFullYear();
                var userId = (localStorage._UserType == "Parent") ? localStorage._SelectedChlidUserId : localStorage._UserId;

                API.get('/KPM/GetActivityKpmReports/' + data.KpmId + "/" + year + "/"
                    + -1 + "/" + userId).then(function (data) {
                        if (data && data.Data) {
                            $scope._kpmActivityMeasuredData = data.Data;
                            global.slideModalShow('#kpmMeasurementDisplay', '.page-header', 'S');
                        }
                    });
            };

            $scope._kpmMeasurementView = function (data) {

                $scope.kpmType = "";

                if (data.KpmTypeLookUpName == "biometrics") {
                    $scope._kpmType = "biometrics";
                    getBiometricsKpmReport(data);
                } else if (data.KpmTypeLookUpName == "exercise" || data.KpmTypeLookUpName == "drill") {
                    $scope._kpmType = "exercisedrill";
                    getActivityKpmReport(data);
                }
            }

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
                    OrganizationId: 0,
                    SportsId: _sportsID,
                    UserId: 0
                };

                if (_isParent) {
                    params.UserId = _selectedChildUserId;
                    params.SportsId = _selectedSportsId;
                }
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
                var kpmModel = {
                    KpmId: $scope._newKpm.KpmId,
                    KpmName: $scope._newKpm.KpmName,
                    KpmTypeId: $scope._newKpm.KpmTypeId,
                    SportsId: 0,
                    KpmSubTypeId: 0,
                    KpmOf: 0,
                    OwnerOrganizationId: 0,
                    IsActive: true,
                    UserId: 0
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
                                OwnerOrganizationId: 0,
                                OwnerUserId: 0,
                                KpmName: '',
                                SportsId: _sportsID,
                                UserId: 0
                            };

                            if (_isParent)
                                filterOptions.UserId = _selectedChildUserId;

                            API.getWithParams('/Kpm/GetKpm', filterOptions).then(function (data) {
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
                pageable: true,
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
                    title: "Actions",
                    width: 180
                }]
            };

            $scope.addKpm = function () {
                initNewKpm();
                global.slideModalShow('#kpmSlider', '.page-header', 'S');
            };

            $scope._editKpm = function (kpm) {

                angular.copy(kpm, $scope._newKpm);

                mapKpmEditModel();
                $scope.onKpmTypeChange();
                $scope.onSportsChange();
                $scope.onStatTypeChange();
                global.slideModalShow('#kpmSlider', '.page-header', 'S');
            };

            $scope._saveKpm = function () {
                var kpmModel = getKpmSaveModel();
                if (_isParent)
                    kpmModel.UserId = _selectedChildUserId;
                API.post('/Kpm/SaveKpm', JSON.stringify(kpmModel)).then(function (res) {
                    initNewKpm();
                    global.slideModalShow('#kpmSlider', '.page-header', 'S');
                    $scope.kpmGrid.dataSource.read();
                });
            };

            $scope._deleteKpm = function (id) {
                if (id) {
                    if (confirm('Do you want to delete?')) {
                        var url = '/Kpm/DeleteKpm/' + id;
                        if (_isParent)
                            url = '/Kpm/DeleteKpm/' + id + '/' + _selectedChildUserId;
                        API.delete(url).then(function (res) {
                            $scope.kpmGrid.dataSource.read();
                        });
                    }
                }
            };

            //Slider
            $("#kpmSliderCloseBtn").click(function (e) {
                global.slideModalShow('#kpmSlider', '.page-header', 'S');
            });
            $scope.kpmMeasurementDisplayCloseBtn = function () {
                global.slideModalShow('#kpmMeasurementDisplay', '.page-header', 'S');
            }





            $('#kpmSliderCompExp').click(function () {
                global.slideModalMinMax('#kpmSlider', '.page-header', 'S');
            });

        }]);

})();