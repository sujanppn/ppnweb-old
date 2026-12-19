

(function (module) {

    module.controller('ProgramBuilderCtrl', ['$scope', '$compile', 'API', 'FileService', '$http', 'blockUI', '$window', 'inform', '$timeout',
        'SchedulerService', '$rootScope', 'customDialogService', 'alertService',
        function ($scope, $compile, API, FileService, $http, blockUI, $window, inform, $timeout, SchedulerService, $rootScope, customDialogService, alertService) {

            window.document.title = "Program Builder";
            var isMobNTab = window.global.isTabOrMobile;

            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            else {
                $scope.isTabNMob = false;
            }

            /*============General Section===========*/
            $window.document.title = "Program Builder";

            var _orgId = 0;

            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = parseInt(localStorage._OrgId);
            }
            else {
                if (localStorage._UserType == "Coach") {
                    location.assign(baseURL + '/admin-c#/redirect');
                }
            }

            $scope.isCoach = localStorage._UserType == "Coach" ? true : false;
            var userId = localStorage._UserId || 0;
            $scope._userId = parseInt(userId);
            $scope.isSuperUser = localStorage._IsSuperUser == "true" ? true : false;
            $scope.isActivitesTab = false;

            //Check if org admin
            $scope._isOrgAdmin = false;
            try {
                if (localStorage._UserType == "Coach") {
                    if (_orgId > 0) {
                        var roles = JSON.parse(localStorage._Roles);
                        $scope._isOrgAdmin = global.getMatchedPropertyByProperty(roles['ROLELIST'], 'OrganizationId', _orgId, 'RoleName') === 'Org_Admin';
                    }
                }
            } catch (e) {
                $scope._isOrgAdmin = false;
                console.log(e);
            }
            var primaryMeasurementType = 0;
            //Sports
            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage._UserType == 'Coach') {
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = parseInt(localStorage._OrgSportsId);
                    $scope._sportsName = localStorage._OrgSportsName.toLowerCase();
                }
            }
            else if (localStorage._UserType == 'Player') {
                if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                    _sportsID = parseInt(localStorage._SelectedSportsId);
                    $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
                }
            }

            //Location $scopes used in schedular dropdown
            $scope.location = {};
            $scope.location.ItemLocations = [];
            //end Location $scope

            $scope._search = {
                ActivityName: "",
                ProgramName: "",
                PBActivityName: "",
                PBActivityTypeId: 0,
                DrillActivityName: ""
            };
            $scope.ActivityGroupsMultiSelect = [];

            $scope._drillFilter = {
                TemplateCategoryId: 0,
                SportId: 0,
                ActivityTypeId: 0
            };
            $scope.isMyDrillTab = false;

            /*============Activity Builder Section===========*/
            $scope._lookupA = {}; //Lookups for activity
            $scope.isExercise = false;

            var _media = {
                videos: [],
                videoUrls: [],
                images: [],
                documents: []
            }
            $scope._activity = {};
            $scope._program = {};
            $scope.bodyPartsMultiSelect = [];

            var resetMedia = function () {
                _media = {
                    videos: [],
                    videoUrls: [],
                    images: [],
                    documents: []
                }
            }

            var mapper = {
                Id: 'Id',
                Value: 'Value'
            };

            var initActivityModel = function () {
                $scope._activity = {
                    PBActivityId: 0,
                    ActivityName: "",
                    Description: "",
                    PBActivityTypeId: 0,
                    PBActivityCategoryId: 0,
                    //ActivityClassificationId: 0,
                    ActivitySubTypeId: 0,
                    IntensityId: 0,
                    MinimumAge: 10,
                    SuggestedDuration: 10,
                    MeasurementTypeId: 0,
                    MeasurementUnitId: 0,
                    IsAccuracyRequired: false,
                    SecurityType: "PR",
                    Price: 0,
                    CanMakeCopy: false,
                    ActivitySportIds: 0,
                    ActivityBodyPartIds: [],
                    PBSkillLevelId: 0,
                    ActivityAgeGroupIds: [],
                    EquipmentIds: [],
                    //ActivityGroupId: 0,
                    OrganizationId: _orgId,
                    IsPublished: true,
                    PBTemplateCategoryId: 0,
                    UseSet: false,
                    AllowMultiRepsMeasurement: false,
                    TotalSets: 1,
                    TotalReps: 1,
                    Tempo: '',
                    UseinKPM: false,
                    AllowPlayertoUseinKPM: ($scope.isCoach) ? true : false
                }
                $scope.isSports = false;
                $scope._tempActivitySportId = 0;
                $scope.ActivityGroupsMultiSelect = [];
                if (_orgId) {
                    if ($scope.isSuperUser) {
                        $scope._activity.SecurityType = "SY";
                    }
                    else {
                        $scope._activity.SecurityType = "OR";
                    }
                }
                resetMedia();
            }

            initActivityModel();

            var initProgramModel = function () {
                $scope._program = {
                    PBTemplateId: 0,
                    PBTemplateName: "",
                    ProgramTypeId: 0,
                    Description: "",
                    SportsIds: 0,
                    ActivityGroupIds: [],
                    PBSkillLevelId: 0,
                    AgeGroupIds: 0,
                    PBCategoryId: 0,
                    MinimumAge: 10,
                    SecurityType: "PR",
                    Price: 0,
                    CanMakeCopy: false,
                    ActivityGroup: null,
                    Notes: "",
                    OrganizationId: _orgId,
                    IsPublished: true,
                    UseScore: false
                };
                $scope.isPBSports = false;
                $scope._tempPBSportId = 0;
                if (_orgId) {
                    $scope._program.SecurityType = "OR";
                }
            }

            initProgramModel();

            var initBreak = function () {
                $scope.breakList = [{
                    PBActivityId: null,
                    ActivityName: "Break",
                    Description: "",
                    PBActivityTypeId: 0,
                    PBActivityCategoryId: 0,
                    ActivityClassificationId: 0,
                    ActivitySubTypeId: 0,
                    IntensityId: 0,
                    MinimumAge: 0,
                    SuggestedDuration: 2,
                    MeasurementTypeId: 0,
                    MeasurementUnitId: 0,
                    IsAccuracyRequired: false,
                    SecurityType: "PR",
                    Price: 0,
                    CanMakeCopy: false,
                    ActivitySportIds: 0,
                    ActivityBodyPartIds: [],
                    PBSkillLevelId: 0,
                    ActivityAgeGroupIds: [],
                    EquipmentIds: [],
                    ActivityGroupId: 0
                }];
            }

            initBreak();

            var setDefaultsForAB = function () {
                try {
                    $scope._activity.ActivityAgeGroupIds = [];
                    $scope._activity.ActivityAgeGroupIds.push(global.getMatchedPropertyByProperty($scope._lookupAgeGroups, 'Value', 'All Ages', 'Id'));
                    $scope.AgeGroupsMultiSelect = global.comapreListWithMapperAndReturnList($scope.AgeGroupsMultiSelect, $scope._activity.ActivityAgeGroupIds, mapper);
                    $scope.bodyPartsMultiSelect = global.comapreListWithMapperAndReturnList($scope.bodyPartsMultiSelect, []);
                    $scope.EquipmentsMultiSelect = global.comapreListWithMapperAndReturnList($scope.EquipmentsMultiSelect, []);
                    $scope._activity.IntensityId = global.getMatchedPropertyByProperty($scope._lookupA.Intensities, 'Value', 'Moderate', 'Id');
                    $scope._activity.PBSkillLevelId = global.getMatchedPropertyByProperty($scope._lookupA.SkillLevels, 'Value', 'Intermediate', 'Id');
                } catch (e) {
                }
                $scope._search.PBActivityTypeId = $scope._activity.PBActivityTypeId;
                $scope._activity.UseSet = false;
                $scope._activity.AllowMultiRepsMeasurement = false;
                $scope._lookupA.ActivityTypes = [];
                $scope._lookupA.ActivityCategories = [];
                $scope._lookupA.ActivitySubTypes = [];
            };

            var setDefaultsForPB = function () {
                try {
                    $scope._program.AgeGroupIds = global.getMatchedPropertyByProperty($scope._lookupAgeGroups, 'Value', 'All Ages', 'Id');
                    $scope._program.PBSkillLevelId = global.getMatchedPropertyByProperty($scope._lookupA.SkillLevels, 'Value', 'Intermediate', 'Id');
                } catch (e) {
                    console.log(e);
                }
                $scope._program.UseScore = false;
            };

            $scope.mselect_kOptions = {
                ActivityGroups: {}
            };

            var getLookupForActivity = function (isInit) {
                API.get('/Ddl/GetActivityInitLookups').then(function (data) {
                    //console.log(data);
                    if (data !== null) {
                        $scope._lookupA = data;
                        //$scope.AgeGroupsMultiSelect = global.addItemIsCheckedAndReturnList(data.AgeGroups);
                        $scope.EquipmentsMultiSelect = global.addItemIsCheckedAndReturnList(data.Equipments);
                        $scope.bodyPartsMultiSelect = global.comapreListWithMapperAndReturnList(data.BodyParts, []);
                        $scope._drillFilter.TemplateCategoryId = global.getMatchedPropertyByProperty(data.TemplateCategories, 'LookupName', 'sports', 'Id');
                        $scope._drillFilter.SportId = _sportsID;
                    }
                });
            }

            getLookupForActivity(true);

            var getAgeLevelLookup = function () {
                API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
                    $scope._lookupAgeGroups = data['AGEGROUP'];
                    $scope.AgeGroupsMultiSelect = global.addItemIsCheckedAndReturnList(data["AGEGROUP"]);
                });
            };
            getAgeLevelLookup();

            var getActivityTypesByCategoryId = function (templateCategoryId, defaultTypeName) {

                if (!templateCategoryId) {
                    templateCategoryId = 0;
                    //$scope._lookupA.ActivityTypes = [];
                    //return;
                }
                API.get('/Ddl/GetActivityTypes/' + templateCategoryId).then(function (data) {
                    if (data !== null) {
                        $scope._lookupA.ActivityTypes = data;

                        if (defaultTypeName) {
                            $scope._activity.PBActivityTypeId = global.getMatchedPropertyByProperty($scope._lookupA.ActivityTypes, 'Value', defaultTypeName, 'Id');
                            $scope.getActivityCategoryByType();
                        }
                    }
                    else {
                        $scope._lookupA.ActivityTypes = [];
                    }
                });
            }

            $scope.getActivityCategoryByType = function () {
                if (!$scope._activity.PBActivityTypeId || !$scope._activity.PBTemplateCategoryId) {
                    $scope._lookupA.ActivityCategories = [];
                    return;
                }

                $scope.isExercise = global.getMatchedValueById($scope._lookupA.ActivityTypes, $scope._activity.PBActivityTypeId) == "Exercise";

                var abSportsId = $scope._tempActivitySportId;
                if (abSportsId === undefined || abSportsId == 0) {
                    abSportsId = null;
                }

                //API.get('/Ddl/GetActivityCategories/' + $scope._activity.PBTemplateCategoryId + '/' + $scope._activity.PBActivityTypeId + '/' + abSportsId).then(function (data) {
                API.get('/Ddl/GetActivityCategories/' + $scope._activity.PBActivityTypeId + '/' + abSportsId).then(function (data) {
                    if (data !== null) {
                        $scope._lookupA.ActivityCategories = data;
                    }
                });

                //getActivityClassification();
                getActivitySubType();
                //getActivityGroupsBySports();
            }

            var getActivitySubType = function () {
                if (!$scope._activity.PBActivityTypeId) {
                    $scope._lookupA.ActivitySubTypes = [];
                    return;
                }

                API.get('/Ddl/GetActivitySubTypes/' + $scope._activity.PBActivityTypeId + '/' + ($scope._tempActivitySportId || null)).then(function (data) {
                    if (data !== null) {
                        $scope._lookupA.ActivitySubTypes = data;
                    }
                });
            }

            $scope.getActivityTypeNameById = function () {
                var id = $scope._activity.PBActivityTypeId || 0;
                if (id !== 0) {
                    return global.getMatchedPropertyByProperty($scope._lookupA.ActivityTypes, 'Id', id, 'Value');
                }
                else {
                    return "Exercise/Drill";
                }
            }

            $scope.isSports = false;
            $scope.isPBSports = false;

            $scope.onChangeCategory = function (defaultActivityTypeName) {
                var categoryName = global.getMatchedPropertyByProperty($scope._lookupA.TemplateCategories, 'Id', $scope._activity.PBTemplateCategoryId, 'Value');
                if (categoryName !== null && categoryName.toLowerCase() == 'sport') { // quickfix
                    $scope.isSports = true;
                }
                else {
                    $scope.isSports = false;
                    $scope._tempActivitySportId = 0;
                }
                getActivityTypesByCategoryId($scope._activity.PBTemplateCategoryId, defaultActivityTypeName);

                $scope.getActivityCategoryByType();
            }

            $scope.getMeasurementUnitByType = function (num) {


                if (!num) {
                    num = '';
                }


                if (num == '') {

                    if ($scope._activity.MeasurementTypeId && !$scope._activity.IsMeasurementPrimary3 && !$scope._activity.IsMeasurementPrimary2) {
                        $scope._activity.IsMeasurementPrimary1 = true;

                        primaryMeasurementType = 1;
                    } else {
                        $scope._activity.IsMeasurementPrimary1 = false;
                        primaryMeasurementType = 0;
                    }
                }
                if (num == 2 || num == '2') {
                    if ($scope._activity.MeasurementTypeId2 && !$scope._activity.IsMeasurementPrimary1 && !$scope._activity.IsMeasurementPrimary3) {
                        $scope._activity['IsMeasurementPrimary' + num] = true;
                        primaryMeasurementType = 2;
                    } else {
                        $scope._activity['IsMeasurementPrimary' + num] = false;
                        primaryMeasurementType = 0;
                    }
                }
                if (num == 3 || num == '3') {
                    if ($scope._activity.MeasurementTypeId3 && !$scope._activity.IsMeasurementPrimary1 && !$scope._activity.IsMeasurementPrimary2) {
                        $scope._activity.IsMeasurementPrimary3 = true;
                        primaryMeasurementType = 3;
                    } else {
                        $scope._activity.IsMeasurementPrimary3 = false;
                        primaryMeasurementType = 0;
                    }
                }

                if (!$scope._activity['MeasurementTypeId' + num]) {
                    $scope._activity['MeasurementTypeId' + num] = 0;
                    $scope._activity['MeasurementUnitId' + num] = 0;
                    $scope._lookupA['MeasurementUnits' + num] = [];
                    return;
                }

                API.get('/Ddl/GetMeasurementUnits/' + $scope._activity['MeasurementTypeId' + num]).then(function (data) {
                    if (data !== null) {
                        $scope._lookupA['MeasurementUnits' + num] = data;
                    }
                });
            };

            $scope.onChangePBCategory = function () {
                var categoryName = global.getMatchedPropertyByProperty($scope._lookupA.TemplateCategories, 'Id', $scope._program.PBTemplateCategoryId, 'Value');
                if (categoryName !== null && categoryName.toLowerCase() == 'sport') { // quickfix
                    $scope.isPBSports = true;
                    if ($scope._tempPBSportId || false) {
                        $scope.getPBActivityGroupsBySports();
                    }
                    else {
                        $scope._lookupP.ActivityGroups = [];
                        try {
                            // $scope.activityGroup_pMultiselect.dataSource.read();
                            getActivityGroupsMultiSelect([]);

                        } catch (e) {

                        }
                    }
                }
                else {
                    $scope.isPBSports = false;
                    $scope._tempPBSportId = 0;
                    $scope.getPBActivityGroupsBySports();
                }

                //getActivityTypesByCategoryId($scope._program.PBTemplateCategoryId);
                getActivityTypesByCategoryId(0);

                $scope.tabs = [];
                $scope.activeTab = {};
                $scope._program.ActivityGroupIds = [];
                $('#situations-wrapper').html("");
            }

            $scope.mselect_kOptions["Skills"] = {
                placeholder: "Select skills..",
                dataTextField: "Value",
                dataValueField: "Id",
                valuePrimitive: true,
                autoBind: false,
                filter: "contains",
                dataSource: {
                    serverFiltering: false,
                    transport: {
                        read: function (e) {
                            e.success($scope._lookupA.SkillLevels);
                        }
                    }
                }
            };

            var getActivityGroupsMultiSelect = function (activityGroupIdArray) {
                $scope.ActivityGroupsMultiSelect = [];

                if (!$scope._program.PBTemplateCategoryId) {
                    return;
                }

                API.get('/Ddl/GetActivityGroups/' + ($scope._tempPBSportId || null) + '/' + $scope._program.PBTemplateCategoryId).then(function (data) {
                    if (data !== null) {
                        $scope._lookupP.ActivityGroups = data;
                        if (activityGroupIdArray && activityGroupIdArray.length > 0) {
                            var addeIsCheckedDataList = global.addItemIsCheckedAndReturnList(data);
                            $scope.ActivityGroupsMultiSelect = global.comapreListWithMapperAndReturnList(addeIsCheckedDataList, activityGroupIdArray, mapper);

                        } else {
                            $scope.ActivityGroupsMultiSelect = global.addItemIsCheckedAndReturnList(data);
                        }
                    }
                });

            };

            $scope.activityGrid_kOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["ActivityBuilderModel"] || [];
                        },
                        total: function (data) {

                            if (data && data["Pagination"]) {
                                return data["Pagination"].TotalRecords;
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

                            var searchTxt = "";
                            var isMyDrill = false;
                            if ($scope.isMyDrillTab === true) {
                                searchTxt = $scope._search["DrillActivityName"];
                                isMyDrill = true;
                            }
                            else {
                                searchTxt = $scope._search["ActivityName"];
                                isMyDrill = false;
                            }

                            var filterOptions = {
                                OrganizationId: _orgId,
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                Direction: dir,
                                Field: field,
                                SearchText: searchTxt,
                                IsMyDrill: isMyDrill,
                            };

                            if ($scope.isActivitesTab) {
                                API.getWithParams('/activitybuilder/Get', filterOptions, { ShowLoader: true }).then(function (data) {
                                    e.success(data["Data"]);
                                });
                            } else {
                                e.success([]);
                            }

                        }
                    },
                    serverPaging: true,
                    serverSorting: true
                    //sort: { field: "ActivityName", dir: "asc" }
                },
                rowTemplate: kendo.template($("#activityRowTemplate").html()),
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
                    title: "Activities",
                    field: "ActivityName",
                    width: 200
                }, {
                    title: "Type",
                    field: "ActivityTypeName",
                    width: 100
                }, {
                    title: "Category",
                    field: "ActivityCategoryName",
                    width: 180
                }, {
                    title: "Minimum age (yrs)",
                    field: "MinimumAge",
                    width: 120
                }, {
                    title: "Duration (mins)",
                    field: "SuggestedDuration",
                    width: 100
                }, {
                    title: "Security",
                    field: "SecurityType",
                    width: 80
                }, {
                    title: "Media",
                    width: 100
                }, {
                    title: "Actions",
                    width: 180
                }]
            };

            // Populate media files in view format/structure
            var populateMediaFiles = function () {
                resetMedia();

                if ($scope._activity.VideoPath && $scope._activity.VideoPath.length) {
                    var videoPaths = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", false);
                    var videoUrls = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", true);

                    if (videoPaths) {
                        for (var i = 0; i < videoPaths.length; i++) {
                            _media.videos.push({
                                name: videoPaths[i].FileName,
                                extension: videoPaths[i].FileExtension,
                                size: videoPaths[i].FileSizeInBytes
                            });
                        }
                    }

                    if (videoUrls) {
                        for (var i = 0; i < videoUrls.length; i++) {
                            _media.videoUrls.push({
                                fileTitle: videoUrls[i].FileTitle,
                                fileUrl: videoUrls[i].FileUrl
                            });
                        }
                    }
                }

                if ($scope._activity.ImagePath && $scope._activity.ImagePath.length) {
                    for (var i = 0; i < $scope._activity.ImagePath.length; i++) {
                        _media.images.push({
                            name: $scope._activity.ImagePath[i].FileName,
                            extension: $scope._activity.ImagePath[i].FileExtension,
                            size: $scope._activity.ImagePath[i].FileSizeInBytes
                        });
                    }
                }
                if ($scope._activity.InstructionFilePath && $scope._activity.InstructionFilePath.length) {
                    for (var i = 0; i < $scope._activity.InstructionFilePath.length; i++) {
                        _media.documents.push({
                            name: $scope._activity.InstructionFilePath[i].FileName,
                            extension: $scope._activity.InstructionFilePath[i].FileExtension,
                            size: $scope._activity.InstructionFilePath[i].FileSizeInBytes
                        });
                    }
                }
            }

            $scope.searchActivities = function (pgNum) {
                try {
                    if ($scope.isMyDrillTab === true) {
                        if (pgNum) {
                            $scope.activityDrillGrid.dataSource.page(pgNum);
                        }
                        $scope.activityDrillGrid.dataSource.read();
                    }
                    else {
                        if (pgNum) {
                            $scope.activityGrid.dataSource.page(pgNum);
                        }
                        $scope.activityGrid.dataSource.read();
                    }

                } catch (e) {
                }
            }


            $scope.getPrimaryValue = function (value, type) {

                if (type === 'measurement1' && value) {
                    primaryMeasurementType = 1;
                    $scope._activity.IsMeasurementPrimary1 = true;

                    $scope._activity.IsMeasurementPrimary2 = false;
                    $scope._activity.IsMeasurementPrimary3 = false;
                } else if (type === 'measurement2' && value) {

                    primaryMeasurementType = 2;
                    $scope._activity.IsMeasurementPrimary2 = true;

                    $scope._activity.IsMeasurementPrimary1 = false;
                    $scope._activity.IsMeasurementPrimary3 = false;

                } else if (type === 'measurement3' && value) {
                    primaryMeasurementType = 3;
                    $scope._activity.IsMeasurementPrimary3 = true;

                    $scope._activity.IsMeasurementPrimary1 = false;
                    $scope._activity.IsMeasurementPrimary2 = false;
                } else {
                    primaryMeasurementType = 0;
                }

			};
			$scope._SendAsActivitySuggestion = function () {
				var activityEmailModel = {
					ActivityName: $scope._activity.ActivityName,
					ActivityDescription: $scope._activity.Description,
					Measurement: $scope._activity.Measurement,
					Subject: $scope._activity.Subject,
					Unit: $scope._activity.Unit,
					Message: $scope._activity.Message
				}
				API.post('/ActivityBuilder/SuggestActivityDropMessage', JSON.stringify(activityEmailModel)).then(function (result) {
					if (result.Data !== null && result.Data !== '') {
					
					}
					else {
						global.slideModalShow("#EmailSuggestionActivity", '.page-header' ,'S');
						$scope._activity.ActivityName = '';
						$scope._activity.Description = '';
						$scope._activity.Measurement = '';
						$scope._activity.Subject = '';
						$scope._activity.Unit = '';
						$scope._activity.Message = '';
					}
				});
			}

            $scope._saveActivity = function (editMode) {
                var tempSports = [];
                if ($scope._tempActivitySportId !== null && $scope._tempActivitySportId !== 0 && $scope._tempActivitySportId !== "") {
                    tempSports.push($scope._tempActivitySportId);
                }

                $scope._activity.ActivitySportIds = [];
                $scope._activity.ActivitySportIds = tempSports;

                var activityModel = {
                    PBActivityId: $scope._activity.PBActivityId,
                    ActivityName: $scope._activity.ActivityName,
                    Description: $scope._activity.Description,
                    PBActivityTypeId: $scope._activity.PBActivityTypeId,
                    PBActivityCategoryId: $scope._activity.PBActivityCategoryId,
                    ActivityClassificationId: $scope._activity.ActivityClassificationId,
                    ActivitySubTypeId: $scope._activity.ActivitySubTypeId,
                    IntensityId: $scope._activity.IntensityId,
                    MinimumAge: $scope._activity.MinimumAge,
                    SuggestedDuration: $scope._activity.SuggestedDuration,
                    MeasurementTypeId: $scope._activity.MeasurementTypeId,
                    MeasurementUnitId: $scope._activity.MeasurementUnitId,
                    IsLowestBest1: $scope._activity.IsLowestBest1,
                    MeasurementTypeId2: $scope._activity.MeasurementTypeId2,
                    MeasurementUnitId2: $scope._activity.MeasurementUnitId2,
                    IsLowestBest2: $scope._activity.IsLowestBest2,
                    AllowNegativeMeasurement1: $scope._activity.AllowNegativeMeasurement1,
                    AllowNegativeMeasurement2: $scope._activity.AllowNegativeMeasurement2,
                    AllowNegativeMeasurement3: $scope._activity.AllowNegativeMeasurement3,
                    MeasurementTypeId3: $scope._activity.MeasurementTypeId3,
                    MeasurementUnitId3: $scope._activity.MeasurementUnitId3,
                    IsLowestBest3: $scope._activity.IsLowestBest3,
                    IsAccuracyRequired: $scope._activity.IsAccuracyRequired,
                    SecurityType: $scope._activity.SecurityType,
                    Price: $scope._activity.Price,
                    CanMakeCopy: $scope._activity.CanMakeCopy,
                    ActivitySportIds: $scope._activity.ActivitySportIds,
                    //ActivityBodyPartIds: $scope._activity.ActivityBodyPartIds || [],
                    ActivityBodyPartIds: global.getListWithIdsByCheckIsCheckedTrue($scope.bodyPartsMultiSelect),
                    PBSkillLevelId: $scope._activity.PBSkillLevelId,
                    //ActivityAgeGroupIds: $scope._activity.ActivityAgeGroupIds,
                    ActivityAgeGroupIds: global.getListWithIdsByCheckIsCheckedTrue($scope.AgeGroupsMultiSelect, mapper),
                    EquipmentIds: global.getListWithIdsByCheckIsCheckedTrue($scope.EquipmentsMultiSelect, mapper) || [],
                    ActivityGroupId: $scope._activity.ActivityGroupId,
                    IsPublished: $scope._activity.IsPublished,
                    OrganizationId: $scope._activity.OrganizationId || _orgId,
                    PBTemplateCategoryId: $scope._activity.PBTemplateCategoryId || 0,
                    TotalSets: $scope._activity.TotalSets || null,
                    TotalReps: $scope._activity.TotalReps || null,
                    Tempo: $scope._activity.Tempo || '',
                    UseSet: $scope._activity.UseSet || false,
                    AllowMultiRepsMeasurement: $scope._activity.AllowMultiRepsMeasurement || false,
                    UseinKPM: $scope._activity.UseinKPM || false,
                    AllowPlayertoUseinKPM: $scope._activity.AllowPlayertoUseinKPM || false,
                    UseInPlayerActivityLog: $scope._activity.UseInPlayerActivityLog || false,
                    DefaultRankingMeasurement: primaryMeasurementType

                }

                // console.log('here')

                //  console.log(activityModel.DefaultRankingMeasurement);

                // return;
                API.post('/activitybuilder/update', JSON.stringify(activityModel)).then(function (result) {
                    //console.log(data);
                    if (editMode) {
                        if (result.Data !== null && result.Data !== '') {
                            $scope._activity.PBActivityId = parseInt(result.Data);
                        }
                    }
                    else {
                        global.slideModalShow("#addActivities", '.page-header');
                        //$("#addActivities").toggle();

                    }
                    $scope.searchActivities();
                });
            }

            $scope._saveAsActivity = function () {
                var config = {
                    YesLabel: "SAVE",
                    NoLabel: "CANCEL",
                    ShowTextbox: true,
                    TextboxValue: $scope._activity.ActivityName + "-copy"
                };
                customDialogService.showDialog("Activity (This will save a new copy)", "Activity Name", config).then(function (res) {
                    if (!res) {
                        alertService.showDialog("Invalid Data", "Please enter activity name.");
                        return;
                    }
                    // save new copy
                    $scope._activity.PBActivityId = 0;
                    $scope._activity.ActivityName = res;
                    $scope._saveActivity(false);
                }, function (res) {
                    //cancel
                });
            }

            $scope._deleteActivity = function (id) {
                if (confirm("Are you sure you want to delete this activity?")) {
                    API.delete('/activitybuilder/delete/' + id).then(function (data) {
                        $scope.searchActivities();
                    });
                }
            }


            $scope._editActivity = function (id) {
                isEdit = true;
                if (id === undefined || id === null || id === 0) {
                    return;
                }

                API.get('/activitybuilder/getdetails/' + id).then(function (data) {
                    //console.log(data);  

                    if (data !== undefined && data !== null) {

                        if (data["Data"].ActivitySportIds !== undefined && data["Data"].ActivitySportIds !== null && data["Data"].ActivitySportIds.length > 0) {
                            $scope._tempActivitySportId = data["Data"].ActivitySportIds[0];
                        }
                        else {
                            $scope._tempActivitySportId = 0;
                        }

                        data["Data"].ActivityAgeGroupIds = (data["Data"].ActivityAgeGroupIds === null) ? [] : data["Data"].ActivityAgeGroupIds;
                        data["Data"].ActivityBodyPartIds = (data["Data"].ActivityBodyPartIds === null) ? [] : data["Data"].ActivityBodyPartIds;

                        $scope._activity = data["Data"];

                        getActivityTypesByCategoryId($scope._activity.PBTemplateCategoryId);
                        $scope.getActivityCategoryByType();
                        $scope.getMeasurementUnitByType('');
                        $scope.getMeasurementUnitByType('2');
                        $scope.getMeasurementUnitByType('3');

                        if ($scope._activity.PBTemplateCategoryName === 'Sport') { // quickfix
                            $scope.isSports = true;
                        }

                        $scope.AgeGroupsMultiSelect = global.comapreListWithMapperAndReturnList($scope.AgeGroupsMultiSelect, data["Data"].ActivityAgeGroupIds, mapper);

                        $scope.bodyPartsMultiSelect = global.comapreListWithMapperAndReturnList($scope.bodyPartsMultiSelect, data["Data"].ActivityBodyPartIds);
                        // alert(JSON.stringify($scope.AgeGroupsMultiSelect));

                        $scope.EquipmentsMultiSelect = global.comapreListWithMapperAndReturnList($scope.EquipmentsMultiSelect, data["Data"].EquipmentIds || [], mapper);

                        populateMediaFiles();

                        if ($scope._activity && $scope._activity.DefaultRankingMeasurement && $scope._activity.DefaultRankingMeasurement != '0') {

                            if ($scope._activity.DefaultRankingMeasurement == 1 || $scope._activity.DefaultRankingMeasurement == "1") {

                                $scope._activity.IsMeasurementPrimary1 = true;

                                $scope._activity.IsMeasurementPrimary2 = false;
                                $scope._activity.IsMeasurementPrimary3 = false;

                            } else if ($scope._activity.DefaultRankingMeasurement == 2 || $scope._activity.DefaultRankingMeasurement == "2") {

                                $scope._activity.IsMeasurementPrimary2 = true;

                                $scope._activity.IsMeasurementPrimary1 = false;
                                $scope._activity.IsMeasurementPrimary3 = false;

                            } else if ($scope._activity.DefaultRankingMeasurement == 3 || $scope._activity.DefaultRankingMeasurement == "3") {
                                $scope._activity.IsMeasurementPrimary3 = true;

                                $scope._activity.IsMeasurementPrimary1 = false;
                                $scope._activity.IsMeasurementPrimary2 = false;

                            }
                        }

                        setTimeout(function () {
                            global.slideModalShow("#addActivities", '.page-header');
                            $(".clickhereActivityInfo").trigger("click");
                        }, 200);
                    }

                });
            }

            $scope.selectInputText = function (e) {
                $(e.target).select();
            }

            $scope._resetActivity = function () {
                $timeout(function () {
                    initActivityModel();
                    global.slideModalShow('#addActivities', '.page-header');
                }, 10);
            }

            $scope._previewActivity = function (id) {
                if (id === undefined || id === null || id === 0) {
                    return;
                }
                API.get('/activitybuilder/getdetails/' + id).then(function (data) {
                    //console.log(data);
                    if (data !== undefined && data !== null) {

                        if (data["Data"].ActivitySportIds !== undefined && data["Data"].ActivitySportIds !== null && data["Data"].ActivitySportIds.length > 0) {
                            $scope._tempActivitySportId = data["Data"].ActivitySportIds[0];
                        }
                        else {
                            $scope._tempActivitySportId = 0;
                        }

                        data["Data"].ActivityAgeGroupIds = (data["Data"].ActivityAgeGroupIds === null) ? [] : data["Data"].ActivityAgeGroupIds;

                        $scope._activity = data["Data"];

                        $scope.getActivityCategoryByType();
                        $scope.getMeasurementUnitByType('');
                        $scope.getMeasurementUnitByType('2');
                        $scope.getMeasurementUnitByType('3');

                        populateMediaFiles();

                        setTimeout(function () {
                            global.slideModalShow("#previewActivities", '.page-header');
                        }, 200);
                    }

                });
            }

            //File upload section
            var getMediaByPBActivityId = function () {
                API.get("/activitybuilder/GetMedia/" + $scope._activity.PBActivityId).then(function (response) {
                    $scope._activity.VideoPath = response.Data.VideoPath;
                    $scope._activity.ImagePath = response.Data.ImagePath;
                    $scope._activity.InstructionFilePath = response.Data.InstructionFilePath;
                    $('.k-upload-files.k-reset').remove();
                    populateMediaFiles();
                    $scope.searchActivities();
                });
            }

            var onFileUploadSuccess = function (res) {
                if (!res.response.IsError) {
                    getMediaByPBActivityId();
                }
            }

            $scope._videoConfig = {
                async: {
                    saveUrl: apiURL + "/activitybuilder/uploadmedia",
                    autoUpload: true
                },
                error: function (e) {
                    try {
                        if (e.XMLHttpRequest.status === 400) {
                            var err = JSON.parse(e.XMLHttpRequest.response);
                            if (err['IsError'] === true) {
                                var html = '';
                                for (var i = 0; i < err['Message'].length; i++) {
                                    html += err['Message'][i].Value + '<br/>';
                                }

                                inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                            }
                        }
                    } catch (e) {
                        console.log('error on video upload');
                    }
                },
                select: function (e) {
                    if ($scope._activity.PBActivityId === null || $scope._activity.PBActivityId === 0) {
                        e.preventDefault();
                        alert("Please save activity first to proceed.");
                    }
                    //else if (e.files[0].rawFile.type !== "video/mp4") {
                    //    e.preventDefault();
                    //    alert("Only .mp4 video format is allowed.");
                    //}
                    else if (e.files[0].size > 5242880) {
                        e.preventDefault();
                        alert('Video size limit is 5MB only');
                    }
                    else if ((e.files.length + _media.videos.length + _media.videoUrls.length) > 1) {
                        e.preventDefault();
                        alert("Only 1 video file/url is allowed to be attached to an activity.");
                    }
                },
                success: onFileUploadSuccess,
                upload: function (e) {
                    e.data = {
                        ActivityId: $scope._activity.PBActivityId,
                        FieldName: "V"
                    };

                    var xhr = e.XMLHttpRequest;
                    xhr.addEventListener("readystatechange", function (e) {
                        if (xhr.readyState == 1 /* OPENED */) {
                            xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
                        }
                    });
                },
                multiple: false,
                files: []
            };

            $scope._imagesConfig = {
                async: {
                    saveUrl: apiURL + "/activitybuilder/uploadmedia",
                    autoUpload: true
                },
                error: function (e) {
                    //console.log(e.XMLHttpRequest.responseText);
                },
                select: function (e) {
                    if ($scope._activity.PBActivityId === null || $scope._activity.PBActivityId === 0) {
                        e.preventDefault();
                        alert("Please save activity first to proceed.");
                    }
                    else if ((e.files.length + _media.images.length) > 5) {
                        e.preventDefault();
                        alert("Maximum only 5 image files are allowed to upload.");
                    }
                    else {
                        for (var i = 0; i < e.files.length; i++) {
                            if (e.files[i].rawFile.type !== "image/jpeg" && e.files[i].rawFile.type != "image/png") {
                                e.preventDefault();
                                alert("Only .jpg & .png image formats are allowed.");
                                break;
                            }
                            else if (e.files[i].size > 307200) {
                                e.preventDefault();
                                alert('File upload size limit is 300KB each');
                                break;
                            }
                        }
                    }
                },
                success: onFileUploadSuccess,
                upload: function (e) {
                    e.data = {
                        ActivityId: $scope._activity.PBActivityId,
                        FieldName: "I"
                    };

                    var xhr = e.XMLHttpRequest;
                    xhr.addEventListener("readystatechange", function (e) {
                        if (xhr.readyState == 1 /* OPENED */) {
                            xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
                        }
                    });
                },
                multiple: true,
                showFileList: true,
                files: []
            };

            $scope._docConfig = {
                async: {
                    saveUrl: apiURL + "/activitybuilder/uploadmedia",
                    autoUpload: true
                },
                error: function (e) {
                    console.log(e);
                },
                select: function (e) {
                    if ($scope._activity.PBActivityId === null || $scope._activity.PBActivityId === 0) {
                        e.preventDefault();
                        alert("Please save activity first to proceed.");
                    }
                    else if (e.files[0].rawFile.type !== "application/pdf") {
                        e.preventDefault();
                        alert("Only .pdf file format is allowed.");
                    }
                    else if (e.files[0].size > 2097152) {
                        alert('File upload size limit is 2MB only');
                        e.preventDefault();
                    }
                    else if ((e.files.length + _media.documents.length) > 1) {
                        e.preventDefault();
                        alert("Maximum only 1 document file is allowed to upload.");
                    }
                },
                success: onFileUploadSuccess,
                upload: function (e) {
                    e.data = {
                        ActivityId: $scope._activity.PBActivityId,
                        FieldName: "D"
                    };
                    var xhr = e.XMLHttpRequest;
                    xhr.addEventListener("readystatechange", function (e) {
                        if (xhr.readyState == 1 /* OPENED */) {
                            xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
                        }
                    });
                },
                multiple: false,
                files: []
            };

            /* Activity video URL */
            $scope.activityVideoUrl = "";
            $scope.activityVideoUrlTitle = "";
            $scope.saveActivityVideoURL = function () {
               /// alert('called');
               /// alert($scope.activityVideoUrl);
                if ($scope.activityVideoUrl) {

                    if ((_media.videos.length + _media.videoUrls.length) > 1) {
                        alert("Only 1 video file/url is allowed to be attached to an activity.");
                        return;
                    }

                    try {
                        $scope.activityVideoUrl = $scope.activityVideoUrl.trim();
                    } catch (e) {
                        console.log(e);

                    }

                    var saveObj = {
                        ActivityId: $scope._activity.PBActivityId,
                        FileTitle: $scope.activityVideoUrlTitle,
                        FileUrl: $scope.activityVideoUrl,
                        FileType: "V",
                        IsUrl: true
                    };

                    console.log(JSON.stringify(saveObj));
                    API.post("/activitybuilder/SaveMediaUrl", saveObj).then(function (data) {
                        getMediaByPBActivityId();
                        $scope.activityVideoUrl = "";
                        $scope.activityVideoUrlTitle = "";
                    });
                }
            };

            //youtube player
            $scope.openVideoPlayer = function (youtubeURL) {

                if (youtubeURL && youtubeURL.indexOf("youtube.com") > -1) {
                    //$scope.$broadcast('callPlayYoutubeVideoCtrl', { ProfileVideoURL: youtubeURL });
                    $rootScope.urlLink(youtubeURL);
                    return;
                } else {
                    window.open(youtubeURL, '_blank');
                    return;
                }
            };

            var _tempVideoPath = "";
            $scope.loadVideo = function (videos) {

                if (videos && videos.length) {
                    _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + videos[0].ActivityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);
                    $("#videoPreview").append(videlem);
                    //$('video source').prop("src", _tempVideoPath);
                    //$("#videoPlayerModal").modal("show");
                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                }
            }

            $scope.downloadPDF = function (files) {
                if (files !== null && files.length > 0) {
                    FileService.download("/activitybuilder/getfile/" + files[0].ActivityFileId, files[0].FileName);
                }
            }

            $scope.previewImages = function (images) {
                var imgs = [];
                blockUI.start();
                for (var i = 0; i < images.length; i++) {
                    $http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId).then(function (response) {
                        if (response.status == 200) {
                            imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
                            if (i === images.length) {
                                $.fancybox.open(imgs,
                                    {
                                        helpers: {
                                            thumbs: {
                                                width: 75,
                                                height: 50
                                            }
                                        }
                                    });
                                blockUI.stop();
                            }
                        }
                    });
                }
            }

            $scope.loadOneVideo = function (activityFileId) {
                if (activityFileId > 0) {
                    _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + activityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);

                    $("#videoPreview").append(videlem);
                    //$("#videoPlayerModal").modal("show");
                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                }
            }

            /* for video slider*/
            $scope.programBuilderVideoCloseBtn = function (e) {
                global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                $('#videoPreview video').detach();
                $('#programBuilderVideo.popupSlide').removeAttr('size');
            };

            $scope.programBuilderVideoCompExp = function () {
                global.slideModalMinMax('#programBuilderVideo', '.page-header');
            };

            $scope.downloadOnePDF = function (file) {
                if (file) {
                    FileService.download("/activitybuilder/getfile/" + file.ActivityFileId, file.FileName);
                }
            }

            $scope.previewOneImage = function (activityFileId) {
                blockUI.start();
                $http.get(apiURL + "/activitybuilder/getimage/" + activityFileId).then(function (response) {
                    if (response.status == 200) {
                        $.fancybox.open({ href: "data:image/jpg;base64," + response.data.Data });
                    }
                    blockUI.stop();
                });
            }

            $scope._deleteActivityFile = function (fileId, field) {
                if (confirm("Are your sure you want to delete it permanently?")) {
                    API.delete("/activitybuilder/deletemedia/" + fileId + "/" + $scope._activity.PBActivityId).then(function (data) {
                        getMediaByPBActivityId();
                    });
                }
            }

            /*============Program Builder Section===========*/
            $scope._tempPBSportId = 0;

            $scope._lookupP = {
                ActivityGroups: []
            }

            $scope.actListMaster = [];
            $scope.activeTab = null;
            $scope.tabs = [];
            $scope.privateEvent = function (privateState) {
                SchedulerService.getIsPrivateEvent(privateState);
                if (privateState) {
                    $("#privateEvent").parent().addClass("isPrivate");
                    $("#privateEvent").parent().removeClass("isPublic");
                }
                else {
                    $("#privateEvent").val(false);
                    $("#privateEvent").parent().removeClass("isPrivate");
                    $("#privateEvent").parent().addClass("isPublic");

                }
            };
            // Schedule program - START
            var isMobNTab = window.global.isTabOrMobile;

            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            else {
                $scope.isTabNMob = false;
            }

            $scope.programType = false;
            $scope.selectedAgeLevelId = 0;
            var teamAndPlayerList = [];
            var editEventUID = '';
            var openEventEditDialog = false;
            var eventTypeIdValue;
            var EventTypeList = [];

            var getEventType = function () {
                API.get("/EventType/GetEventTypes").then(function (result) {
                    EventTypeList = result['Data'];
                    var data = result['Data'];
                    for (var i = 0; i < data.length; i++) {
                        if (data[i].EventTypeName === "Program") {
                            eventTypeIdValue = data[i].EventTypeId;
                        }
                    }
                });
            };
            getEventType();

            $scope._signUpRequired = {
                EventMetaId: '',
                SignedUp: null,
                AttendingFlag: null
            };

            var allPlayerId = _orgId + ":" + "Organization";
            var endDateWithOneHourAdd;
            var editEventDetails = {};

            $scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);

            var filterByCondition = {
                arrayView: [{ type: "agenda" }],
                eventFilter: false,
                defaultEventtypeVal: 0,
                moduleName: "ProgramBuilder"
            };
            $scope.showHideEventType = true;
            $scope.showHideProgramType = true;

            $scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();

            $scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);

            //$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

            $scope.coachDataSource = SchedulerService.getCoachDataSource();

            $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

            $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope);

            $scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
                var programTypeId = 0;
                if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined") {

                    programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId");
                }
                $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);

            }

            $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

            // Get all the required lookups for coach - new design pattern
            SchedulerService.getLookupsForCoach($scope);

            if (!$scope.isCoach) {
                SchedulerService.getLookupsForPlayer($scope);
            }

            //event image uploader
            SchedulerService.eventImageForCoach($scope);

            $scope._scheduleProgram = function (program) {

                API.get('/programbuilder/getdetails/' + program.PBTemplateId).then(function (data) {
                    //console.log(data.Data);displayHeader
                    //$('.programGrid').attr('style', 'display: none !important');

                    $('.km-pane-wrapper').attr('style', 'display: block !important');

                    //var winHeight = $('body').height();

                    //if (!isMobNTab) {
                    //    setTimeout(function () {
                    //        $('.k-widget.k-window').css({ 'top': '65px' });
                    //        $('.k-window-content.k-content').css({ 'overflow-y': 'scroll', 'max-height': winHeight - 130 });
                    //    }, 2000);
                    //}
                    //else {
                    //    var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length-1];
                    //    var zIndexVal = $(prevOpenedSliderId).css('z-index');
                    //    zIndexVal = parseInt(zIndexVal) + 1;
                    //    $('.km-pane-wrapper').css({'z-index':zIndexVal});
                    //}


                    $scope.schedulerOptions.addEvent(
                        {
                            ActionType: 'PBScheduler',
                            Data: {
                                EventTitle: program.PBTemplateName,
                                EventTypeId: eventTypeIdValue || 5,
                                ProgramTypeCode: data.Data.ProgramTypeCode,
                                ProgramTypeId: data.Data.ProgramTypeId,
                                AgeLevelId: (data.Data.AgeGroupIds !== undefined && data.Data.AgeGroupIds.length > 0) ? data.Data.AgeGroupIds[0] : 0,
                                PBTemplateId: data.Data.PBTemplateId,
                                PBTemplateName: program.PBTemplateName,
                                AgeLevelName: program.AgeGroupsName
                            }
                        });
                });
            };

            $scope.addProgramTypeCode = function (eventTypeId) {
                if (eventTypeId != null && $scope.eventTypeDataSource1) {
                    var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", eventTypeId, "LookUpName");
                    $scope.showHideProgramType = false;
                    $scope.tournamentFlag = false;

                    if (lookUpName === "program") {
                        $scope.showHideProgramType = true;
                    }
                    else if (lookUpName === "tournament") {
                        $scope.tournamentFlag = true;
                    }
                }
            };

            $scope.addEventNotes = function (eventMetaId) {
                $scope.EventNoteLits = [];
                if (eventMetaId != 0 && eventMetaId != null) {
                    $scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
                }
                $("#eventNotes").modal('show');
            };

            $scope.onCreateIndividualEventChange = function (val) {
                SchedulerService.onCreateIndividualEventChange($scope, val);
            };

            $scope.checkImportanceLevel = function (e) {
                var val = '';
                e = e || event;
                var cb = e.srcElement || e.target;
                if (cb.type !== 'checkbox') { return true; }
                var cbxs = document.getElementById('radiocb').getElementsByTagName('input'), i = cbxs.length;
                while (i--) {
                    if (cbxs[i].type && cbxs[i].type == 'checkbox' && cbxs[i].id !== cb.id) {
                        cbxs[i].checked = false;
                    }
                }
                $scope.importanceLevelVal = $('#radiocb :checked').val();
                SchedulerService.getAddImportanceClass(val);
            };

            $scope.handleCreateIndividualCheckbox = function (val) {
                SchedulerService.handleCreateIndividualCheckbox($scope, val);
            };

            $scope.saveEventNote = function () {
                $("#eventNotes").modal('hide');
            };

            SchedulerService.getScriptFunction();

            SchedulerService.commonServices($scope);

            ////add Invitees List by Template
            var clearFunction = function () {
                $scope.inviteeFilter = {
                    Name: '',
                    Type: '',
                    GradYears: [],
                    AgeGroupIds: ($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
                    CurrentSeasonOnly: true,
                    DobStart: '',
                    DobEnd: ''
                };
                $('#graduationYearId').val('');
                $('#playerAndTeamNameId').val('');
            };
            clearFunction();
            $scope.invitessListPush = [];
            var inviteesCount = 0;
            var isSaveinvitees = false;
            $scope.isDateOfBirth = false;
            $scope.addInvitees = function () {
                clearFunction();
                SchedulerService.getAgeLevelDataSource($scope);
                if (inviteesCount == 0) {
                    inviteesCount = inviteesCount + 1;
                    $scope.attendees_kOptions = SchedulerService.getAttendeesDataSource($scope);
                }
                else {
                    $("#inviteesTemplateGrid").data("kendoGrid").dataSource.read();
                }

                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
            };

            $scope.searchByInviteesName = function (isDateOfBirth) {
                $scope.isDateOfBirth = isDateOfBirth;
                $("#inviteesTemplateGrid").data("kendoGrid").dataSource.read();
            };

            $scope.selectAllPlayers = function () {
                var len = $scope.inviteestPlayerList.length;
                if ($('#chk_pAll').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        $scope.invitessListPush.push({ ID: $scope.inviteestPlayerList[i].ID, Name: $scope.inviteestPlayerList[i].Name, index: $scope.inviteestPlayerList[i].ID.split(":").join('') });
                        $('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).prop('checked', true);
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {

                        angular.forEach($scope.invitessListPush, function (obj, key) {
                            angular.forEach($scope.inviteestPlayerList, function (dObj, key) {
                                if (obj.ID === dObj.ID) {
                                    var index = global.getMatchedIndexByObject($scope.invitessListPush, 'ID', obj.ID)
                                    if (index >= 0) {
                                        $scope.invitessListPush.splice(index, 1);
                                    }
                                }

                            });
                        });

                        $('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).prop('checked', false);
                        $('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).removeAttr('checked');
                        //$scope.invitessListPush = [];
                    }
                }
            }

            $scope.checkboxChecked = function (item, isTrue) {
                var checkBoxid = item.ID.split(":").join('');
                if (isTrue) {
                    $scope.invitessListPush.push({ ID: item.ID, Name: item.Name, index: checkBoxid });
                }
                else {
                    var index = global.getMatchedIndexByObject($scope.invitessListPush, 'ID', item.ID)
                    if (index >= 0) {
                        $scope.invitessListPush.splice(index, 1);
                    }
                }
            }

            $scope.removeInvitees = function (item) {
                $scope.attendeesIdList = [];
                var index = global.getMatchedIndexByObject($scope.invitessListPush, 'ID', item.ID)
                if (index >= 0) {
                    $scope.invitessListPush.splice(index, 1);
                    $('#invitees' + item.index).prop('checked', false);
                }
                angular.forEach($scope.invitessListPush, function (obj, key) {
                    $scope.attendeesIdList.push(obj.ID)
                });
            }

            $scope.saveAllInvitees = function () {
                //add Invitees data in orginal invitees list here//
                $scope.attendeesIdList = [];
                angular.forEach($scope.invitessListPush, function (obj, key) {
                    $scope.attendeesIdList.push(obj.ID)
                });
                angular.copy($scope.invitessListPush, $scope.orginalInviteesNameList);
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
            };

            $scope.closeInvittesSlider = function () {
                $scope.invitessListPush = [];
                angular.copy($scope.orginalInviteesNameList, $scope.invitessListPush);
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
            };

            $scope.inviteesSettingCompExp = function () {
                global.slideModalMinMax('#inviteesSetting', '.page-header', 'L', { 'z-index': '10080' });
            };

            //end Invitees List by template 


            //Add Template filter by age garoup and Program type
            $scope.AgeGroupId = 0;
            $scope.ProgramTypeCode = 0;
            $scope.txtProgramTemplateSearch = '';
            var countAddFunction = 0;
            $scope.addTemplate = function () {
                $scope.ProgramTypeId = 0;
                $('#txtProgramTemplate').val('');
                $scope.txtProgramTemplateSearch = '';
                SchedulerService.getAgeLevelDataSource($scope);
                $scope.ProgramTypeCode = ($scope.programTypeDataSourceList.length > 0) ? $scope.programTypeDataSourceList[0].ProgramTypeCode : '';
                if (countAddFunction == 0) {
                    countAddFunction = countAddFunction + 1;
                    $scope.programGrid_kOptions = SchedulerService.getProgramTemplateList($scope);
                }
                else {
                    $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
                }

                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#templateSetting', '.page-header', 'L', configs);
            };
            $scope.selectProgramTemplate = function (item) {

                var AgeGroupName = '';
                if (item.PBTemplateName == "None") {
                    item.PBTemplateName = '';
                }
                else {
                    AgeGroupName = global.getMatchedPropertyById($scope.ageLevelList, $scope.AgeGroupId, 'Value');
                    AgeGroupName = "(" + AgeGroupName + ")";
                };
                var configs = {
                    'z-index': '10080'
                };
                $scope.programTemplateName = item.PBTemplateName;
                $scope.programTemplateId = item.PBTemplateId;
                global.slideModalShow('#templateSetting', '.page-header', 'L', configs);
            };
            $scope.ProgramTypeCodeChange = function (programTypeCode, ageGroupId) {
                var programTypeId = 0;
                if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined" && programTypeCode != '' && programTypeCode !== '') {
                    programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId");
                }
                $scope.AgeGroupId = ageGroupId;
                $scope.ProgramTypeId = programTypeId;
                if ($scope.ProgramTypeCode != 0 && $scope.AgeGroupId != 0) {
                    $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
                }
            }
            $scope.seartTemplateByText = function (txtVal) {
                $scope.txtProgramTemplateSearch = txtVal;
                $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
            };
            $(document).on('click', '#templateSettingCompExp', function () {
                var configs = {
                    'z-index': '10008'
                };
                $timeout(function () {
                    global.slideModalMinMax('#templateSetting', '.page-header', 'L', configs);
                }, 100);
            });

            $scope.closeSlide = function () {
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#templateSetting', '.page-header', 'L', configs);
                $('#templateSetting.popupSlide').removeAttr('size');

            };
            $scope.expTemplateSettingSlider = function () {
                global.slideModalMinMax('#templateSetting', '.page-header', 'L', '');
            };
            //End Program Template 

            // Schedule program - END

            var getLookupForProgram = function () {
                API.get("/ProgramBuilder/GetPBInitLookups").then(function (data) {
                    //console.log(data);
                    $scope._lookupP = data;
                });
            }

            getLookupForProgram();

            $scope.getPBCategoryById = function (id) {
                return global.getMatchedPropertyByProperty($scope._lookupP.PBCategories, 'Id', id, 'Value');;
            }

            $scope.getPBActivityGroupsBySports = function () {
                try {
                    getActivityGroupsMultiSelect([]);
                } catch (e) {
                    console.log(e);
                }
            }

            $scope.getPBMeasurementUnitByType = function (id) {
                if (!id) {
                    return [];
                }
                var m = global.getMatchedListByProperty($scope._lookupP.MeasurementUnits, 'ParentId', id);
                if (m !== null) {
                    return m;
                }
                else {
                    return [];
                }
            }

            $scope.programGrid_kOptionsForBuilder = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["ProgramTemplate"];
                        },
                        total: function (data) {
                            return data["Pagination"].TotalRecords;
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
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                Direction: dir,
                                Field: field,
                                SearchText: $scope._search["ProgramName"]
                            };
                            API.getWithParams('/programbuilder/get', filterOptions, { ShowLoader: true }).then(function (data) {
                                //console.log(data);
								$scope.orgProgramList = [];
								//$scope.orgProgramList = data.Data.PBTemplateId;
								$scope.orgProgramList = data.Data.ProgramTemplate;
								
                                e.success(data["Data"]);
                            });
                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#programRowTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
				columns: [
					{
						headerTemplate: "<input type='checkbox'  class='k-checkbox' id='chk_progAll' ng-click='selectAllProgram()' /><label class='k-checkbox-label' for='chk_progAll'></label>",
						width: 20
					},{
                    title: "Programs",
                    field: "PBTemplateName",
                    width: 200
                }, {
                    title: "Type",
                    field: "ProgramTypeName",
                    width: 120
                }, {
                    title: "Category",
                    field: "PBTemplateCategoryName",
                    width: 100
                }, {
                    title: "Age Level",
                    field: "AgeGroupsName",
                    width: 80
                }, {
                    title: "Min. Age",
                    field: "MinimumAge",
                    width: 80
                }, {
                    title: "Security",
                    field: "SecurityTypeFullName",
                    width: 100
                }, {
                    title: "Actions",
                    width: 180
                }, {
                    title: "Schedule",
                    width: 100
                }]
            };

            $scope.getMeasurementTypeById = function (id) {
                if (id) {
                    return global.getMatchedPropertyByProperty($scope._lookupA.MeasurementTypes, 'Id', id, 'Value');
                }
                else {
                    return '';
                }
            }

            $scope.getMeasurementUnitById = function (id) {
                if (id) {
                    return global.getMatchedPropertyByProperty($scope._lookupP.MeasurementUnits, 'Id', id, 'Value');
                }
                else {
                    return '';
                }
            }

            $scope.searchPrograms = function () {
                try {
                    $scope.programGrid.dataSource.read();
                } catch (e) {

                }
            }

			$scope.selectAllProgram = function () {
				if ($('#chk_progAll').prop('checked')) {
					for (var i = 0; i < $scope.orgProgramList.length; i++) {
						if ($scope.orgProgramList[i].SecurityType !=="PR") {
							$('#chk_prog' + $scope.orgProgramList[i].PBTemplateId).prop('checked', true);
						}
					}
				}
				else {
					for (var i = 0; i < $scope.orgProgramList.length; i++) {
							$('#chk_prog' + $scope.orgProgramList[i].PBTemplateId).prop('checked', false);
							$('#chk_prog' + $scope.orgProgramList[i].PBTemplateId).removeAttr('checked');
					}
				}
			}
			$scope.childOrgModel = {
				SelectedChildOrgId: 0,
				ChildOrgList: []
			};
			$scope.childOrgModel.ChildOrgList = [];
			$scope.childOrgModel.SelectedChildOrgId = 0;
			var isSportsWise = true;
			$scope.openCopyProgramToChildOrgSlider = function () {
				API.get("/Organization/GetAllOrgsWithAdminPermission/" + _orgId + "/" + isSportsWise).then(function (data) {
					if (data.Data && data.Data.length) {
						$scope.childOrgModel.ChildOrgList = data.Data;
					}
					getSelectedProgram();
					global.slideModalShow('#copyProgramToChildOrgSlider', '.page-header', 'S');
				});
				
			}
			$scope.onChildOrgChange = function (orgId) {
				$scope.childOrgModel.SelectedChildOrgId = orgId;
			}
			$scope.copyProgramToOrg = function () {
				if (confirm("Do you want to copy these programs ?")) {
					var len = $scope.orgProgramList.length;
					var selectedProgramIds = [];
					for (var i = 0; i < len; i++) {
						if ($('#chk_prog' + $scope.orgProgramList[i].PBTemplateId).prop('checked')) {
							selectedProgramIds.push($scope.orgProgramList[i].PBTemplateId);
						}
					}
					var obj = {
						FromOrganizationId : _orgId,
						ToOrganizationId : $scope.childOrgModel.SelectedChildOrgId,
						PBTemplateIds: selectedProgramIds.join(", ")
					};
					API.post("/ProgramBuilder/CopyProgramToOrganization", obj).then(function (data) {
						$('#chk_progAll').prop('checked', false);
						$('#chk_progAll').removeAttr('checked');
						$scope.selectAllProgram();
						$scope.selectedProgramShowInSlider = [];
						selectedProgramShowInSlider = [];
						global.slideModalShow('#copyProgramToChildOrgSlider', '.page-header', 'S');
						$('#copyProgramToChildOrgSlider.popupSlide').attr('size', '');
					});
				}
			}

			var selectedProgramShowInSlider = [];
			var getSelectedProgram = function () {
				var len = $scope.orgProgramList.length;
				selectedProgramShowInSlider = [];
				for (var i = 0; i < len; i++) {
					if ($scope.orgProgramList[i].SecurityType !== "PR") {
						if ($('#chk_prog' + $scope.orgProgramList[i].PBTemplateId).prop('checked')) {
							selectedProgramShowInSlider.push($scope.orgProgramList[i]);
						}
					}
				}
				$scope.selectedProgramShowInSlider = selectedProgramShowInSlider;
			};
			$scope.removeFromSelectedList = function (item) {
				var index = $scope.selectedProgramShowInSlider.indexOf(item)
				$scope.selectedProgramShowInSlider.splice(index, 1);
				for (var i = 0; i < $scope.orgProgramList.length; i++) {
					if ($scope.orgProgramList[i].PBTemplateId == item.PBTemplateId) {
						$('#chk_prog' + $scope.orgProgramList[i].PBTemplateId).removeAttr('checked');
					}
				}
			};
			$scope.copyProgramToChildOrgSliderCloseBtn = function () {
				global.slideModalShow('#copyProgramToChildOrgSlider', '.page-header', 'S');
				$('#copyProgramToChildOrgSlider.popupSlide').attr('size', '');
			};
			$scope.copyProgramToChildOrgSliderCompExp = function () {
				global.slideModalMinMax('#copyProgramToChildOrgSlider', '.page-header', 'S');
			};
            $scope._resetProgram = function () {
                $timeout(function () {
                    initProgramModel();
                    $scope.tabs = [];
                    global.slideModalShow('#addPrograms', '.page-header');
                }, 10);
            }

            $scope._deleteProgram = function (id) {
                if (confirm("Are you sure you want to delete this program template?")) {
                    API.delete('/programbuilder/delete/' + id).then(function (data) {
                        $scope.searchPrograms();
                        $scope.tabs = [];
                    });
                }
            }

            $scope._editProgram = function (id) {

                if (!id) {
                    return;
                }
                API.get('/programbuilder/getdetails/' + id).then(function (data) {
                    //console.log(data);

                    if (data !== undefined && data !== null) {

                        if (data["Data"].SportsIds !== undefined && data["Data"].SportsIds !== null && data["Data"].SportsIds.length > 0) {
                            $scope._tempPBSportId = data["Data"].SportsIds[0];
                            $scope.isPBSports = true;
                        }
                        else {
                            $scope._tempPBSportId = 0;
                        }
                        // $scope.getPBActivityGroupsBySports();

                        var tempPBAgeGroupIds = data["Data"].AgeGroupIds;
                        data["Data"].AgeGroupIds = [];
                        if (tempPBAgeGroupIds) {
                            data["Data"].AgeGroupIds = tempPBAgeGroupIds[0];
                        }

                        $scope._program = data["Data"];

                        getActivityGroupsMultiSelect(data.Data.ActivityGroupIds);

                        //getActivityTypesByCategoryId($scope._program.PBTemplateCategoryId);
                        getActivityTypesByCategoryId(0);
                        $scope.getActivityCategoryByType();

                        // show activities json accordingly
                        var pbaJson = $scope._program.ActivitiesJson;
                        $scope.tabs = [];
                        var tempTabs = [];
                        if (pbaJson !== null && pbaJson.length > 0) {

                            for (var i = 0; i < pbaJson.length; i++) {
                                tempTabs.push({
                                    ActivityGroupId: pbaJson[i].ActivityGroupId,
                                    ActivityGroupName: pbaJson[i].ActivityGroupName,
                                    SituationCount: pbaJson[i].SituationCount,
                                    ActivityCount: pbaJson[i].ActivityCount,
                                    Situation: [],
                                    Duration: pbaJson[i].Duration
                                });

                                for (var j = 0; j < pbaJson[i].SituationCount; j++) {
                                    if (j < pbaJson[i].Situations.length) {
                                        tempTabs[i].Situation.push({
                                            SituationId: pbaJson[i].Situations[j].SituationId,
                                            SituationName: pbaJson[i].Situations[j].SituationName,
                                            DisplayOrder: pbaJson[i].Situations[j].DisplayOrder,
                                            Activity: []
                                        });

                                        for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
                                            tempTabs[i].Situation[j].Activity.push([]);
                                        }
                                        for (var k = 0; k < pbaJson[i].ActivityCount; k++) {

                                            if (pbaJson[i].Situations[j].Activities[k]) {
                                                tempTabs[i].Situation[j].Activity[pbaJson[i].Situations[j].Activities[k].DisplayOrder].push({
                                                    PBActivityId: pbaJson[i].Situations[j].Activities[k].ActivityId,
                                                    PBTemplateActivityId: pbaJson[i].Situations[j].Activities[k].PBTemplateActivityId,
                                                    ActivityName: pbaJson[i].Situations[j].Activities[k].ActivityName,
                                                    MeasurementTypeId: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId,
                                                    MeasurementUnitId: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId,
                                                    MeasurementTypeId2: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId2,
                                                    MeasurementUnitId2: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId2,
                                                    MeasurementTypeId3: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId3,
                                                    MeasurementUnitId3: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId3,
                                                    IsAccuracyRequired: pbaJson[i].Situations[j].Activities[k].IsAccuracyRequired,
                                                    IsEvaluationRequired: pbaJson[i].Situations[j].Activities[k].IsEvaluationRequired,
                                                    DisplayOrder: pbaJson[i].Situations[j].Activities[k].DisplayOrder,
                                                    SuggestedDuration: pbaJson[i].Situations[j].Activities[k].ActivityDuration,
                                                    VideoPath: pbaJson[i].Situations[j].Activities[k].VideoPath,
                                                    ImagePath: pbaJson[i].Situations[j].Activities[k].ImagePath,
                                                    InstructionFilePath: pbaJson[i].Situations[j].Activities[k].InstructionFilePath,
                                                    TotalSets: pbaJson[i].Situations[j].Activities[k].TotalSets,
                                                    TotalReps: pbaJson[i].Situations[j].Activities[k].TotalReps,
                                                    Tempo: pbaJson[i].Situations[j].Activities[k].Tempo,
                                                    UseSet: pbaJson[i].Situations[j].Activities[k].UseSet,
                                                    AllowMultiRepsMeasurement: pbaJson[i].Situations[j].Activities[k].AllowMultiRepsMeasurement

                                                });
                                            }
                                        }
                                    }
                                }
                            }

                            $scope.tabs = tempTabs;
                            getActivityInPB();
                            $scope.onTabClick($scope.tabs[0].ActivityGroupId);
                        }

                        $timeout(function () {
                            global.slideModalShow("#addPrograms", '.page-header');
                        }, 10);
                    }

                });
            }

            $scope.previewProgram = function (id) {
                if (id === undefined || id === null || id === 0) {
                    return;
                }
                API.get('/programbuilder/getdetails/' + id).then(function (data) {
                    //console.log(data);
                    if (data !== undefined && data !== null) {
                        if (data["Data"].SportsIds !== undefined && data["Data"].SportsIds !== null && data["Data"].SportsIds.length > 0) {
                            $scope._tempPBSportId = data["Data"].SportsIds[0];
                            $scope.isPBSports = true;
                        }
                        else {
                            $scope._tempPBSportId = 0;
                        }
                        $scope.getPBActivityGroupsBySports();

                        $scope._program = data["Data"];

                        // show activities json accordingly
                        var pbaJson = $scope._program.ActivitiesJson;
                        $scope.tabs = [];
                        var tempTabs = [];
                        if (pbaJson !== null && pbaJson.length > 0) {
                            for (var i = 0; i < pbaJson.length; i++) {
                                tempTabs.push({
                                    ActivityGroupId: pbaJson[i].ActivityGroupId,
                                    ActivityGroupName: pbaJson[i].ActivityGroupName,
                                    SituationCount: pbaJson[i].SituationCount,
                                    ActivityCount: pbaJson[i].ActivityCount,
                                    Situation: [],
                                    Duration: pbaJson[i].Duration
                                });
                                for (var j = 0; j < pbaJson[i].SituationCount; j++) {
                                    if (j < pbaJson[i].Situations.length) {
                                        tempTabs[i].Situation.push({
                                            SituationName: pbaJson[i].Situations[j].SituationName,
                                            Activity: []
                                        });
                                        for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
                                            tempTabs[i].Situation[j].Activity.push([]);
                                        }
                                        for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
                                            if (pbaJson[i].Situations[j].Activities[k]) {
                                                tempTabs[i].Situation[j].Activity[pbaJson[i].Situations[j].Activities[k].DisplayOrder].push({
                                                    PBActivityId: pbaJson[i].Situations[j].Activities[k].ActivityId,
                                                    ActivityName: pbaJson[i].Situations[j].Activities[k].ActivityName,
                                                    MeasurementTypeId: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId,
                                                    MeasurementUnitId: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId,
                                                    MeasurementTypeId2: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId2,
                                                    MeasurementUnitId2: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId2,
                                                    MeasurementTypeId3: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId3,
                                                    MeasurementUnitId3: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId3,
                                                    IsAccuracyRequired: pbaJson[i].Situations[j].Activities[k].IsAccuracyRequired,
                                                    IsEvaluationRequired: pbaJson[i].Situations[j].Activities[k].IsEvaluationRequired,
                                                    DisplayOrder: pbaJson[i].Situations[j].Activities[k].DisplayOrder,
                                                    SuggestedDuration: pbaJson[i].Situations[j].Activities[k].ActivityDuration,
                                                    VideoPath: pbaJson[i].Situations[j].Activities[k].VideoPath,
                                                    ImagePath: pbaJson[i].Situations[j].Activities[k].ImagePath,
                                                    InstructionFilePath: pbaJson[i].Situations[j].Activities[k].InstructionFilePath,
                                                    TotalSets: pbaJson[i].Situations[j].Activities[k].TotalSets,
                                                    TotalReps: pbaJson[i].Situations[j].Activities[k].TotalReps,
                                                    Tempo: pbaJson[i].Situations[j].Activities[k].Tempo,
                                                    UseSet: pbaJson[i].Situations[j].Activities[k].UseSet,
                                                    AllowMultiRepsMeasurement: pbaJson[i].Situations[j].Activities[k].AllowMultiRepsMeasurement

                                                });
                                            }
                                        }
                                    }
                                }
                            }

                            $scope.tabs = tempTabs;
                            //getActivityInPB();
                            $scope.onTabClickFromPBDetail($scope.tabs[0].ActivityGroupId);

                        }

                        $timeout(function () {
                            global.slideModalShow("#previewPrograms", '.page-header');
                        }, 10);
                    }

                });
            }

            //Drag N Drop Section

            $scope._masterConfig = function () {
                var config = {
                    group: { name: 'master', pull: 'clone', put: false },
                    animation: 150,
                    sort: false,
                    handle: ".list-handel"
                };
                return config;
            }

            $scope._breakConfig = function () {
                var config = {
                    group: { name: 'break', pull: 'clone', put: false },
                    animation: 150,
                    sort: false
                };
                return config;
            };

            $scope._config = function (tIndex, sIndex, aIndex) {
                var config = {
                    group: { name: 'program', pull: true, put: ['master', 'break'] },
                    animation: 150,
                    sort: false,
                    handle: ".program-li-handel",
                    filter: '.fa-times',
                    onFilter: function (evt) {
                        try {
                            //console.log('onFilter');
                            var tabIndex = parseInt($(evt.from).attr('t-index'));
                            var situationIndex = parseInt($(evt.from).attr('s-index'));
                            var activityIndex = parseInt($(evt.from).attr('a-index'));

                            $(evt.item).parents('li.program-li').remove();
                            //$scope.tabs[tabIndex].Situation[situationIndex].Activity[activityIndex].splice(evt.oldIndex, 1);
                            $scope.tabs[tabIndex].Situation[situationIndex].Activity[activityIndex] = [];
                            //Retotal duration on activity remove
                            $scope.getDurationByActivityGroup(tabIndex);
                            $scope.$apply();

                        } catch (e) {
                            console.log('Error removing activity.');
                            console.log(e);
                        }
                    },
                    onAdd: function (item, evt) {
                        var config = {
                            T: parseInt(tIndex),
                            S: parseInt(sIndex),
                            A: parseInt(aIndex)
                        }

                        try {
                            if ($scope.tabs[config["T"]].Situation[config["S"]].Activity[config["A"]].length > 1) {
                                // alert('You can not add multiple activity in one section');
                                $scope.tabs[config["T"]].Situation[config["S"]].Activity[config["A"]].splice(evt.newIndex, 1);
                            }
                            $scope.$apply();
                            //QuickFix
                            $scope.onTabClick($scope.activeTab.ActivityGroupId);
                            //Retotal duration on activity add
                            var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                            $scope.getDurationByActivityGroup(tabIndex);
                        } catch (e) {
                            console.log(e);
                        }
                    }
                };
                return config;
            }

            $scope._configPbTabs = {
                group: { name: 'pbtabs', pull: false, put: false },
                animation: 150,
                sort: true,
                onSort: function (item, evt) {
                    //var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                    $scope.onTabClick($scope.activeTab.ActivityGroupId);
                }
            }

            $scope.generateActivityTabs = function () {

                $scope._program.ActivityGroupIds = global.getListWithIdsByCheckIsCheckedTrue($scope.ActivityGroupsMultiSelect, mapper);

                if ($scope._program.ActivityGroupIds.length > 0) {
                    $scope.tabs = [];
                    $('#situations-wrapper').html('');

                    angular.forEach($scope._program.ActivityGroupIds, function (v, k) {
                        $scope.tabs.push(getDefaultTabConfig(v, global.getMatchedValueById($scope._lookupP.ActivityGroups, v, k)));
                    });

                    $scope.activeTab = $scope.tabs[0];
                    getActivityInPB();

                    $timeout(function () {
                        $(".act-tab").removeClass('current');
                        $("#tabs_" + $scope.activeTab.ActivityGroupId).addClass("current");
                    }, 500);

                    $scope.addSituationContainer();
                    $scope.addActivityContainer();
                    generateTemplateTabwise(0);
                } else {

                    if ($scope._program.PBTemplateCategoryId && $scope._program.PBTemplateCategoryId != '0') {
                        alert('Please select activity TAB first.');

                    } else {
                        alert('Please select category & activity TAB.');
                    }
                }

            };

            var getDefaultTabConfig = function (id, title, displayOrder) {
                return {
                    ActivityGroupId: id,
                    ActivityGroupName: title ? title : "",
                    SituationCount: 0,
                    ActivityCount: 0,
                    Situation: [],
                    Duration: 0,
                    DisplayOrder: displayOrder
                };
            };

            $scope.onTabClick = function (id) {
                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', id);
                $scope.activeTab = $scope.tabs[tabIndex];

                $timeout(function () {
                    $(".act-tab").removeClass('current');
                    $("#tabs_" + id).addClass("current");
                }, 0);

                try {
                    if ($scope.activeTab.SituationCount == 0) {
                        $scope.addSituationContainer();
                        $scope.addActivityContainer();
                    }
                    else if ($scope.activeTab.ActivityCount == 0) {
                        $scope.addActivityContainer();
                    }
                    generateTemplateTabwise(tabIndex);

                } catch (e) {
                    $("#situations-wrapper").html("");
                    console.log(e);
                }
            }

            $scope.onTabClickFromPBDetail = function (id) {
                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', id);
                $scope.activeTab = $scope.tabs[tabIndex];

                $timeout(function () {
                    $(".act-tab-detail").removeClass("current");
                    $("#tabs\\_" + id).addClass("current");
                }, 10);
            }

            var getActivityInPB = function () {
                var params = {
                    OrganizationId: _orgId,
                    PBActivityTypeId: $scope._search.PBActivityTypeId || 0,
                    Page: 1,
                    PageSize: 500,
                    SearchText: $scope._search.PBActivityName
                };

                API.getWithParams('/activitybuilder/SearchInPb', params).then(function (data) {
                    if (!global.isNullOrUndefined(data['Data'])) {
                        $scope.actListMaster = data['Data']['Activity'];
                    }
                    else {
                        $scope.actListMaster = [];
                    }
                });
            }

            $scope._searchPBActivityList = function () {
                getActivityInPB();
            }

            var checkIfMeasurementTypeIsNone = function (typeId, unitId) {
                if (typeId && typeId !== '0') {
                    if (unitId) {
                        return unitId;
                    }
                    else {
                        return 0;
                    }
                }
                else {
                    return 0;
                }
            }
            $scope.act = [];
            $scope._saveProgram = function () {

                var tempIndex = [];

                var tempPBSports = [];
                if ($scope._tempPBSportId !== null && $scope._tempPBSportId !== 0 && $scope._tempPBSportId !== "") {
                    tempPBSports.push($scope._tempPBSportId);
                }
                $scope._program.SportsIds = [];
                $scope._program.SportsIds = tempPBSports;
                $scope._program.OrganizationId = ($scope._program.OrganizationId === null) ? _orgId : $scope._program.OrganizationId;

                var isSituationEmpty = true;
                var tempTabs = $scope.tabs;
                var tempActivity;
               //var hasDuplicateOrder = false;

                var tabJSON = [];
                loop1: for (var i = 0; i < tempTabs.length; i++) {
                    tabJSON.push({
                        ActivityGroupId: tempTabs[i].ActivityGroupId,
                        ActivityGroupName: tempTabs[i].ActivityGroupName,
                        SituationCount: tempTabs[i].SituationCount,
                        ActivityCount: tempTabs[i].ActivityCount,
                        Situation: [],
                        Duration: tempTabs[i].Duration,
                        DisplayOrder: i
                    });

                    for (var j = 0; j < tempTabs[i].SituationCount; j++) {
                        isSituationEmpty = true;

                        tabJSON[i].Situation.push({
                            SituationId: tempTabs[i].Situation[j].SituationId || 0,
                            SituationName: tempTabs[i].Situation[j].SituationName,
                            DisplayOrder: j,
                            Activity: []
                        });

                        for (var k = 0; k < tempTabs[i].Situation[j].Activity.length; k++) {

                            //if (tempTabs[i]['Situation'][j]['Activity'][k].length > 1) {
                            //    hasDuplicateOrder = true;
                            //    break loop1;
                            //}

                            if (tempTabs[i]['Situation'][j]['Activity'][k].length > 0) {

                                //take first activity in array
                                tempActivity = tempTabs[i]['Situation'][j]['Activity'][k][0];

                                tabJSON[i].Situation[j].Activity.push({
                                    ActivityId: tempActivity.PBActivityId,
                                    PBTemplateActivityId: tempActivity.PBTemplateActivityId || 0,
                                    MeasurementTypeId: global.replaceNullOrUndefined(tempActivity.MeasurementTypeId, 0),
                                    MeasurementUnitId: checkIfMeasurementTypeIsNone(tempActivity.MeasurementTypeId, tempActivity.MeasurementUnitId),
                                    MeasurementTypeId2: global.replaceNullOrUndefined(tempActivity.MeasurementTypeId2, 0),
                                    MeasurementUnitId2: checkIfMeasurementTypeIsNone(tempActivity.MeasurementTypeId2, tempActivity.MeasurementUnitId2),
                                    MeasurementTypeId3: global.replaceNullOrUndefined(tempActivity.MeasurementTypeId3, 0),
                                    MeasurementUnitId3: checkIfMeasurementTypeIsNone(tempActivity.MeasurementTypeId3, tempActivity.MeasurementUnitId3),
                                    IsAccuracyRequired: false, //global.replaceNullOrUndefined(tempActivity.IsAccuracyRequired, false),
                                    IsEvaluationRequired: false, //global.replaceNullOrUndefined(tempActivity.IsEvaluationRequired, false),
                                    ActivityDuration: tempActivity.SuggestedDuration,
                                    UseSet: tempActivity.UseSet,
                                    AllowMultiRepsMeasurement: tempActivity.AllowMultiRepsMeasurement,
                                    TotalSets: tempActivity.TotalSets,
                                    TotalReps: tempActivity.TotalReps,
                                    Tempo: tempActivity.Tempo ? tempActivity.Tempo : '',
                                    DisplayOrder: k
                                });
                                isSituationEmpty = false;
                            }
                        }

                        //if (isSituationEmpty) {
                        //    tempIndex.push({ iIndex: i, jIndex: j });
                        //}
                    }
                }

                //if (hasDuplicateOrder) {
                //    tabJSON = [];
                //    alertService.showDialog("Invalid Data", "One activity container can have only one activity. Please review it.");
                //    return;
                //}

                // Remove sections(situations) with no activity
                //var iIdxOld = '';
                //var iIdxNew = '';
                //var jIdxNew = '';
                //var emptyCount = 0;
                //for (var i = 0; i < tempIndex.length; i++) {

                //    iIdxNew = tempIndex[i]['iIndex'];
                //    jIdxNew = tempIndex[i]['jIndex'];

                //    if (iIdxOld !== iIdxNew) {
                //        emptyCount = 0;
                //    }

                //    tabJSON[iIdxNew].Situation.splice(jIdxNew - emptyCount, 1);
                //    emptyCount += 1;

                //    tabJSON[iIdxNew].SituationCount -= 1;
                //    iIdxOld = iIdxNew;

                //    if (tabJSON[iIdxNew].SituationCount === 0) {
                //        tabJSON[iIdxNew].ActivityCount = 0;
                //    }
                //}

                $scope._program.ActivityGroup = tabJSON;

                var tempPBAgeGroupIds = [];

                if ($scope._program.AgeGroupIds) {
                    tempPBAgeGroupIds.push($scope._program.AgeGroupIds);
                }

                var programModel = {
                    PBTemplateId: $scope._program.PBTemplateId,
                    PBTemplateName: $scope._program.PBTemplateName,
                    ProgramTypeId: $scope._program.ProgramTypeId,
                    Description: $scope._program.Description,
                    SportsIds: $scope._program.SportsIds,
                    ActivityGroupIds: global.getListWithIdsByCheckIsCheckedTrue($scope.ActivityGroupsMultiSelect, mapper) || [],
                    //  ActivityGroupIds: $scope._program.ActivityGroupIds || [],
                    PBSkillLevelId: $scope._program.PBSkillLevelId,
                    AgeGroupIds: tempPBAgeGroupIds, //$scope._program.AgeGroupIds,
                    PBTemplateCategoryId: $scope._program.PBTemplateCategoryId,
                    MinimumAge: $scope._program.MinimumAge,
                    SecurityType: $scope._program.SecurityType,
                    Price: $scope._program.Price,
                    CanMakeCopy: $scope._program.CanMakeCopy,
                    ActivityGroup: $scope._program.ActivityGroup,
                    Notes: $scope._program.Notes,
                    //OrganizationId: $scope._program.OrganizationId || _orgId,
                    OrganizationId: _orgId,
                    IsPublished: $scope._program.IsPublished,
                    UseScore: $scope._program.UseScore
                };

                API.post('/ProgramBuilder/Update', JSON.stringify(programModel)).then(function (data) {
                    $timeout(function () {
                        $scope._program.AgeGroupIds = tempPBAgeGroupIds;
                        global.slideModalShow("#addPrograms", '.page-header');
                        //$("#addPrograms").toggle();
                        initProgramModel();
                        $('#activityContainer').html('');
                        $scope.tabs = [];
                        $scope.searchPrograms();
                    }, 10);
                });

            }

            $scope._saveAsProgram = function () {
                var config = {
                    YesLabel: "SAVE",
                    NoLabel: "CANCEL",
                    ShowTextbox: true,
                    TextboxValue: $scope._program.PBTemplateName + "-copy"
                };
                customDialogService.showDialog("Program Template (This will save a new copy)", "Program Template Name", config).then(function (res) {
                    if (!res) {
                        alertService.showDialog("Invalid Data", "Please enter program template name.");
                        return;
                    }
                    // save new copy
                    $scope._program.PBTemplateId = 0;
                    $scope._program.PBTemplateName = res;
                    $scope._saveProgram();

                }, function (res) {
                    //cancel
                });
            }

            $scope._cancelProgram = function () {
                $timeout(function () {
                    initProgramModel();
                    $('#activityContainer').html('');
                    $scope.tabs = [];
                    global.slideModalShow('#addPrograms', '.page-header');
                }, 10);
            }

            $scope.getDurationByActivityGroup = function (tabIndex) {
                var t = $scope.tabs[tabIndex];
                var totalTabDuration = 0;

                for (var i = 0; i < t.Situation.length; i++) {
                    for (var j = 0; j < t.Situation[i].Activity.length; j++) {
                        if (t.Situation[i].Activity[j].length > 0) {
                            totalTabDuration += t.Situation[i].Activity[j][0].SuggestedDuration;
                        }
                    }
                }
                $scope.activeTab.Duration = $scope.tabs[tabIndex].Duration = totalTabDuration;
            }

            // DND Changes - START

            var getNumberArray = function (start, end) {
                var arr = [];
                for (var i = start; i <= end; i++) {
                    arr.push({ Id: i, Value: i });
                }
                return arr;
            }

            $scope.lookupStatic = {
                Sets: getNumberArray(1, 10),
                Reps: getNumberArray(1, 50)
            };

            var generateTemplateTabwise = function (tabIndex) {
                var activeGroup = $scope.tabs[tabIndex];
                var situationHtml = '', activityHtml = '';
                var situationId = '';
                var model = '';

                for (var i = 0; i < activeGroup.SituationCount; i++) {

                    situationId = 'situation_' + tabIndex.toString() + i.toString();
                    model = 'tabs[' + tabIndex + '].Situation[' + i + ']';
                    activityHtml = '';

                    for (var j = 0; j < activeGroup.ActivityCount; j++) {
                        activityHtml += getDNDActivityContainerHTML(tabIndex, i, j);
                    }

                    situationHtml +=
                        '<div class="situation" id="' + situationId + '" style="min-height: 200px;border-bottom: 1px solid #CCC;">' +
                        '<div class="clearfix">' +
                        '<input type="text" ng-model="' + model + '.SituationName' + '" placeholder="Section Name" class="form-control pull-left situationInput" />';
                    if (!$scope._program.IsUsed) {
                        situationHtml += '<button class="btn fa fa-times right" title="Remove this section" ng-click="deleteSituationByIndex(' + tabIndex + ', ' + i + ')"></button>';
                    }
                    situationHtml += '</div>' +
                        '<div class="form-group activities-wrapper">' + activityHtml + '</div>' +
                        '</div>';
                }

                $timeout(function () {
                    $("#situations-wrapper").html("").append(situationHtml);
                    $compile($("#situations-wrapper").contents())($scope);
                }, 100);
            }

            var getDefaultActivity = function () {
                return {
                    ActivityDuration: 0,
                    ActivityId: 0,
                    DisplayOrder: 0,
                    IsAccuracyRequired: false,
                    IsEvaluationRequired: false,
                    MeasurementTypeId: 0,
                    MeasurementUnitId: 0
                };
            }

            var getDefaultSituation = function (situationName) {
                return {
                    SituationId: 0,
                    SituationName: situationName || '',
                    TotalDuration: 0,
                    Activity: []
                };
            }

            var getDNDActivityContainerHTML = function (tabIndex, situationIndex, activityIndex) {
                var id = 'activity_' + tabIndex.toString() + situationIndex.toString() + activityIndex.toString();
                var repeatModel = 'a in tabs[' + tabIndex + '].Situation[' + situationIndex + '].Activity[' + activityIndex + '] track by $index';
                var emptyRepeatModel = 'tabs[' + tabIndex + '].Situation[' + situationIndex + '].Activity[' + activityIndex + '].length==0';

                var activityHtml =
                    '<ul id="' + id + '" class="program-ul" ng-sortable="_config(' + tabIndex + ',' + situationIndex + ',' + activityIndex + ')" t-index="' + tabIndex + '" s-index="' + situationIndex + '" a-index="' + activityIndex + '">' +
                    //'<li class="program-li clearfix" ng-if="' + emptyRepeatModel + '">' +
                    //    '<div class="program-ul-empty ghost"> DRAG AND DROP ACTIVITY HERE</div>' +
                    //'</li>' +                
                    '<li class="program-li clearfix" ng-repeat="' + repeatModel + '" ng-if="a!=undefined">' +
                    '<div ng-if="a.PBActivityId!=null">' +
                    '<div class="program-li-handel pull-left">' +
                    '<i class="fa fa-fw fa-arrows"></i>' +
                    '</div>' +
                    '<div class="program-li-body pull-left clearfix">' +
                    '<div class="prg-li-body-second pull-left">' +
                    '<div class="clearfix">' +
                    '<div class="pull-left plbs-first">' +
                    '<div class="prg-li-title" title="{{a.ActivityName}}">{{a.ActivityName}}</div>' +
                    '<div class="prg-li-duration">{{a.SuggestedDuration}} mins' +
                    '&nbsp;&nbsp;&nbsp;&nbsp;<span class="prg-li-duration" ng-if="a.MeasurementTypeId>0">{{getMeasurementUnitById(a.MeasurementUnitId)}}&nbsp;({{getMeasurementTypeById(a.MeasurementTypeId)}})</span></div>' +
                    '</div>' +
                    '<div class="pull-right plbs-second">' +
                    '<i class="fa fa-fw fa-film" ng-click="loadVideo(a.VideoPath)" title="Preview video" ng-if="a.VideoPath && a.VideoPath.length &&a.VideoPath[0].IsUrl==false"></i>' +
                    '<i class="fa fa-fw fa-film" title="Preview video" ng-click="openVideoPlayer(a.VideoPath[0].FileUrl)" ng-if="a.VideoPath && a.VideoPath.length && a.VideoPath[0].IsUrl==true"></i>' +
                    '<i class="fa fa-fw fa-camera" ng-click="previewImages(a.ImagePath)" title="Preview images" ng-if="a.ImagePath.length != null && a.ImagePath.length > 0"></i>' +
                    // '<span class="for-rating"> 5.6 </span>'+
                    '</div>' +
                    '</div>' +
                    '</div>' +
                    '<div class="prg-li-body-third click-popup pull-right">' +
                    '<div class="value-set" style="min-height:36px;padding-top:10px;">' +
                    //'Set <br/>measurements' +
                    'Measurements' +
                    '</div>' +
                    '<div class="drag-popup" style="display:none;">' +
                    '<div class="drag-y-n-btn program-li-score clearfix">' +
                    '<label class="pull-left">Use Sets & Reps<span>:</span></label>' +
                    '<span class="pull-left"><input class="pull-left" type="checkbox" kendo-mobile-switch ng-model="a.UseSet" ng-change="a.AllowMultiRepsMeasurement=a.UseSet" k-on-label="\'YES\'" k-off-label="\'NO\'" /></span>' +
                    '</div>' +
                    '<div class="drag-select-wrap program-li-m-type clearfix" ng-show="a.UseSet==true">' +
                    '<label class="pull-left">Sets<span>:</span></label>' +
                    '<select class="form-control pull-right" ng-model="a.TotalSets" ng-options="a.Id as a.Value for a in lookupStatic.Sets" ng-init="a.TotalSets?(a.TotalSets=a.TotalSets):(a.TotalSets=1)">' +
                    '</select>' +
                    '</div>' +
                    '<div class="drag-select-wrap program-li-m-type clearfix" ng-show="a.UseSet==true">' +
                    '<label class="pull-left">Reps<span>:</span></label>' +
                    '<select class="form-control pull-right" ng-model="a.TotalReps" ng-options="a.Id as a.Value for a in lookupStatic.Reps" ng-init="a.TotalReps?(a.TotalReps=a.TotalReps):(a.TotalReps=1)">' +
                    '</select>' +
                    '</div>' +
                    '<div class="drag-y-n-btn program-li-score clearfix" ng-show="a.UseSet==true">' +
                    '<label class="pull-left">Enable Measurement in Reps<span>:</span></label>' +
                    '<span class="pull-left"><input class="pull-left" type="checkbox" kendo-mobile-switch ng-init="a.AllowMultiRepsMeasurement =getAllowMultiRepsMeasurementValue(a.PBTemplateActivityId,a.AllowMultiRepsMeasurement,a.UseSet)"  ng-model="a.AllowMultiRepsMeasurement"  k-on-label="\'YES\'" k-off-label="\'NO\'" /></span><br/>' +
                    '<span class="info fs-11 pull-left">(This will allow measurement in each Reps)</span>' +
                    '</div>' +
                    '<div class="clearfix" ng-show="a.UseSet==true"><hr style="margin-top:0px;margin-bottom:5px;"/></div>' +
                    //'<div class="drag-y-n-btn program-li-score clearfix">' +
                    //    '<label class="pull-left">Use score (To evalutate players)<span>:</span></label>' +
                    //    '<input class="pull-left" type="checkbox" kendo-mobile-switch ng-model="a.IsEvaluationRequired" k-on-label="\'YES\'" k-off-label="\'NO\'" />' +
                    //'</div>' +
                    //'<div class="drag-y-n-btn program-li-score clearfix" style="display:none;">' +
                    //    '<label class="pull-left">Accuracy<span>:</span></label>' +
                    //    '<input class="pull-left" type="checkbox" kendo-mobile-switch ng-model="a.IsAccuracyRequired" k-on-label="\'YES\'" k-off-label="\'NO\'" />' +
                    //'</div>' +
                    '<div class="drag-duration-popup drag-select-wrap program-li-m-type clearfix">' +
                    '<label class="pull-left">Duration(mins)<span>:</span></label>' +
                    '<input type="number" placeholder="Duration" class="form-control pull-left" ng-model="a.SuggestedDuration" ng-blur="getDurationByActivityGroup(' + tabIndex + ')"/>' +
                    '</div>' +
                    '<div class="drag-duration-popup drag-select-wrap program-li-m-type clearfix">' +
                    '<label class="pull-left">Tempo<span>:</span></label>' +
                    '<input type="text" placeholder="eg. 4-1-2-1" class="form-control pull-left" ng-model="a.Tempo"/>' +
                    '</div>' +
                    '<div class="drag-select-wrap program-li-m-type clearfix">' +
                    '<label class="pull-left" style="width:100%">Measurement(Type, Unit)</label>' +
                    '</div>' +
                    '<div class="drag-select-wrap program-li-m-type p-li-m-wrap clearfix" style="margin-bottom:2px;">' +
                    //'{{getMeasurementTypeById(a.MeasurementTypeId)}} <span ng-if="a.MeasurementTypeId">-</span> {{getMeasurementUnitById(a.MeasurementUnitId)}}' +
                    '<select class="form-control pull-right" ng-options="m.Id as m.Value for m in getPBMeasurementUnitByType(a.MeasurementTypeId)" ng-model="a.MeasurementUnitId" disabled>' +
                    '<option value="">None</option>' +
                    '</select>' +
                    '<select class="form-control pull-right" ng-options="m.Id as m.Value for m in _lookupA.MeasurementTypes" ng-model="a.MeasurementTypeId" disabled>' +
                    '<option value="">None</option>' +
                    '</select>' +
                    '</div>' +
                    '<div class="drag-select-wrap program-li-m-type p-li-m-wrap clearfix" style="margin-bottom:2px;">' +
                    //'{{getMeasurementTypeById(a.MeasurementTypeId2)}} <span ng-if="a.MeasurementTypeId2">-</span> {{getMeasurementUnitById(a.MeasurementUnitId2)}}' +
                    '<select class="form-control pull-right" ng-options="m.Id as m.Value for m in getPBMeasurementUnitByType(a.MeasurementTypeId2)" ng-model="a.MeasurementUnitId2" disabled>' +
                    '<option value="">None</option>' +
                    '</select>' +
                    '<select class="form-control pull-right" ng-options="m.Id as m.Value for m in _lookupA.MeasurementTypes" ng-model="a.MeasurementTypeId2" disabled>' +
                    '<option value="">None</option>' +
                    '</select>' +
                    '</div>' +
                    '<div class="drag-select-wrap program-li-m-type p-li-m-wrap clearfix" style="margin-bottom:2px;">' +
                    //'{{getMeasurementTypeById(a.MeasurementTypeId3)}} <span ng-if="a.MeasurementTypeId3">-</span> {{getMeasurementUnitById(a.MeasurementUnitId3)}}' +
                    '<select class="form-control pull-right" ng-options="m.Id as m.Value for m in getPBMeasurementUnitByType(a.MeasurementTypeId3)" ng-model="a.MeasurementUnitId3" disabled>' +
                    '<option value="">None</option>' +
                    '</select>' +
                    '<select class="form-control pull-right" ng-options="m.Id as m.Value for m in _lookupA.MeasurementTypes" ng-model="a.MeasurementTypeId3" disabled>' +
                    '<option value="">None</option>' +
                    '</select>' +
                    '</div>' +
                    '<div class="drag-popup-save">' +
                    '<button class="btn btn-save" style="width:100% !important;margin-top:5px;">OK</button>' +
                    '</div>' +
                    '</div>' +
                    '</div>' +
                    '</div>' +
                    '<div class="program-li-tail pull-left">' +
                    '<i class="fa fa-fw fa-times"></i>' +
                    '</div>' +
                    '</div>' +
                    '<div ng-if="a.PBActivityId==null">' +
                    '<div class="program-li-handel break-handel pull-left">' +
                    '<i class="fa fa-fw fa-arrows"></i>' +
                    '</div>' +
                    '<div class="program-li-body break-body pull-left clearfix">' +
                    '<div class="prg-li-break-body-title pull-left">' +
                    '<div class="prg-li-title">Break</div>' +
                    '</div>' +
                    '<div class="prg-li-body-duration click-popup pull-right">' +
                    '<div class="drag-duration">{{a.SuggestedDuration}} mins</div>' +
                    '<div class="drag-popup" style="display:none;">' +
                    '<div class="drag-duration-popup clearfix">' +
                    '<label class="pull-left">Duration(mins)<span>:</span></label>' +
                    '<input type="number" placeholder="Duration" class="form-control pull-left" ng-model="a.SuggestedDuration" ng-blur="getDurationByActivityGroup(' + tabIndex + ')"  />' +
                    '</div>' +
                    '<div class="drag-popup-save">' +
                    '<button class="btn btn-save" style="width:100% !important;margin-top:5px;">OK</button>' +
                    '</div>' +
                    '</div>' +
                    '</div>' +
                    '</div>' +
                    '<div class="program-li-tail program-break-tail pull-left">' +
                    '<i class="fa fa-fw fa-times"></i>' +
                    '</div>' +
                    '</div>' +
                    '</li>' +
                    '</ul>';
                return activityHtml;
            }
            $scope.getAllowMultiRepsMeasurementValue = function (pBTemplateActivityId, allowMultiRepsMeasurement, useSet) {
                if (pBTemplateActivityId > 0 && allowMultiRepsMeasurement && useSet) {
                    return true;
                }
                else if (!pBTemplateActivityId && useSet) {
                    return true;
                }
                return false;
            }
            var rearrangeSections = function (tabIndex, situationIndex) {
                var sections = $scope.tabs[tabIndex].Situation;
                var rearrangedSections = [];
                for (var i = 0; i < sections.length; i++) {
                    if (situationIndex !== i) {
                        rearrangedSections.push(sections[i]);
                    }
                }
                $scope.tabs[tabIndex].Situation = rearrangedSections;
                generateTemplateTabwise(tabIndex);
                $scope.getDurationByActivityGroup(tabIndex);
            }

            // Remove any section by index
            $scope.deleteSituationByIndex = function (tabIndex, situationIndex) {

                if (confirm("Do you want to delete this section?")) {
                    var activeGroup = $scope.tabs[tabIndex];
                    var sc = activeGroup.SituationCount;
                    if (sc > 0) {
                        $scope.tabs[tabIndex].SituationCount -= 1;
                        $("#situation_" + tabIndex.toString() + situationIndex).remove();
                        if ($scope.tabs[tabIndex].SituationCount === 0) {
                            $scope.tabs[tabIndex].ActivityCount = 0;
                        }
                        rearrangeSections(tabIndex, situationIndex);
                    }
                }

            }

            $scope.addSituationContainer = function () {

                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                var activeGroup = $scope.tabs[tabIndex];
                var sc = activeGroup.SituationCount;

                var id = 'situation_' + tabIndex.toString() + activeGroup.SituationCount.toString();
                var model = 'tabs[' + tabIndex + '].Situation[' + activeGroup.SituationCount + ']';
                var activityHtml = '';

                $scope.tabs[tabIndex].SituationCount += 1;
                $scope.tabs[tabIndex].Situation.push(getDefaultSituation('Section - ' + $scope.tabs[tabIndex].SituationCount));

                // Case when activity is already present
                if (activeGroup.SituationCount > 1 && activeGroup.ActivityCount > 0) {
                    for (var i = 0; i < activeGroup.ActivityCount; i++) {
                        $scope.tabs[tabIndex].Situation[activeGroup.SituationCount - 1].Activity.push([]);
                        activityHtml += getDNDActivityContainerHTML(tabIndex, activeGroup.SituationCount - 1, i);
                    }
                }

                var situationHtml =
                    '<div class="situation" id="' + id + '" style="min-height: 200px;border-bottom: 1px solid #CCC;">' +
                    '<div class="clearfix">' +
                    '<input type="text" ng-model="' + model + '.SituationName' + '" placeholder="Section Name" class="form-control pull-left situationInput" />' +
                    '<button class="btn fa fa-times right" title="Remove this section" ng-click="deleteSituationByIndex(' + tabIndex + ', ' + sc + ')"></button>' +
                    '</div>' +
                    '<div class="form-group activities-wrapper">' + activityHtml + '</div>' +
                    '</div>';

                $timeout(function () {
                    $("#situations-wrapper").append(situationHtml);
                    $compile($("#" + id).contents())($scope);
                }, 100);
            }

            $scope.removeSituationContainer = function () {

                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                var activeGroup = $scope.tabs[tabIndex];

                if (activeGroup.SituationCount < 1) {
                    return;
                }

                if (activeGroup.SituationCount === 1 && activeGroup.ActivityCount > 0) {
                    $scope.tabs[tabIndex].ActivityCount = 0;
                }

                $scope.tabs[tabIndex].SituationCount += (-1);
                $scope.tabs[tabIndex].Situation.splice(activeGroup.SituationCount);

                var situationId = "#situation_" + tabIndex.toString() + activeGroup.SituationCount.toString();
                $(situationId).remove();

                $scope.getDurationByActivityGroup(tabIndex);
            }

            $scope.addActivityContainer = function () {
                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                var activeGroup = $scope.tabs[tabIndex];
                var activityWrapper;

                if (activeGroup.SituationCount < 1) {
                    return;
                }
                else {
                    for (var i = 0; i < activeGroup.SituationCount; i++) {
                        $scope.tabs[tabIndex].Situation[i].Activity.push([]);
                        var activityHtml = getDNDActivityContainerHTML(tabIndex, i, activeGroup.ActivityCount);
                        var situationId = '#situation_' + tabIndex.toString() + i.toString();
                        activityWrapper = $(situationId).find('.activities-wrapper');
                        activityWrapper.append(activityHtml);
                        $compile(activityWrapper.contents())($scope);
                    }
                    $scope.tabs[tabIndex].ActivityCount += 1;
                }
            }

            $scope.removeActivityContainer = function () {
                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                var activeGroup = $scope.tabs[tabIndex];

                if (activeGroup.SituationCount < 1) {
                    return;
                }

                $scope.tabs[tabIndex].ActivityCount += (-1);

                for (var i = 0; i < activeGroup.SituationCount; i++) {
                    $scope.tabs[tabIndex].Situation[i].Activity.splice(activeGroup.ActivityCount);
                    var id = '#activity_' + tabIndex.toString() + i.toString() + activeGroup.ActivityCount.toString();
                    $(id).remove();
                }

                $scope.getDurationByActivityGroup(tabIndex);
            }

            $scope.addActivityContainerValidation = function () {
                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', $scope.activeTab.ActivityGroupId);
                if ($scope.tabs[tabIndex].SituationCount < 1) {
                    return false;
                }
                else {
                    return true;
                }
            }

            $scope.removeSituationContainerValidation = function () {
                return false;
            }

            // DND Changes - END
            //Popup dialog handling scripts

            var expandState = false;

            $scope.addProgramsBtn = function (e) {
                $timeout(function () {
                    var array = [];
                    getActivityGroupsMultiSelect(array);
                    initProgramModel();
                    setDefaultsForPB();
                    $('#situations-container').html('');
                    $scope.tabs = [];
                    global.slideModalShow('#addPrograms', '.page-header', '', '');
                }, 10);
            };

            $scope.addPrgCloseBtn = function (e) {
                initProgramModel();
                $('#situations-container').html('');
                $scope.tabs = [];
                global.slideModalShow('#addPrograms', '.page-header');
                $('#addPrograms.popupSlide').removeAttr('size');
            };

            $scope.addProgramsCompExp = function () {
                global.slideModalMinMax('#addPrograms', '.page-header', '', '');
            };

            $scope.addActivitiesBtn = function () {
                $timeout(function () {
                    initActivityModel();
                    setDefaultsForAB();

                    if ($scope.isMyDrillTab === true) {
                        $scope._activity.PBTemplateCategoryId = $scope._drillFilter.TemplateCategoryId;
                        $scope.onChangeCategory('Drill');
                        $scope._tempActivitySportId = $scope._drillFilter.SportId;
                    }

                    global.slideModalShow('#addActivities', '.page-header');
                    $(".clickhereActivityInfo").trigger("click");
                }, 10);
			};

			$scope.sendEmailSuggestion = function () {
					global.slideModalShow('#EmailSuggestionActivity', '.page-header','S');
					$(".clickhereActivityInfo").trigger("click");
			
			};

            $scope.addActivitiesCloseBtn = function (e) {
                $timeout(function () {
                    initActivityModel();
                    global.slideModalShow('#addActivities', '.page-header');
                    $('#addActivities.popupSlide').removeAttr('size');

                }, 10);
            };

            $scope.addActivitiesCompExp = function () {
                global.slideModalMinMax('#addActivities', '.page-header');
            };

			$scope.EmailSuggestionActivityCloseBtn = function (e) {
					global.slideModalShow('#EmailSuggestionActivity', '.page-header' ,'S');
					$('#EmailSuggestionActivity.popupSlide').removeAttr('size');

			};

			$scope.EmailSuggestionActivityCompExp = function () {
				global.slideModalMinMax('#EmailSuggestionActivity', '.page-header', 'S');
			};
            $scope.previewActivitiesCloseBtn = function (e) {
                $timeout(function () {
                    initActivityModel();
                    global.slideModalShow('#previewActivities', '.page-header');
                    $('#previewActivities.popupSlide').removeAttr('size');

                }, 10);
            };

            $scope.previewActivitiesCompExp = function () {
                global.slideModalMinMax('#previewActivities', '.page-header');
            };

            $scope.previewProgramsCloseBtn = function (e) {
                initProgramModel();
                $('#situations-container').html('');
                $scope.tabs = [];
                global.slideModalShow('#previewPrograms', '.page-header');
                $('#previewPrograms.popupSlide').removeAttr('size');
            };

            $scope.previewProgramsCompExp = function () {
                global.slideModalMinMax('#previewPrograms', '.page-header');
            };

            $scope.getActivitesLst = function () {
                $scope.isActivitesTab = true;
                $scope.isMyDrillTab = false;
                $scope._search.ActivityName = "";
                try {
                    $scope.activityGrid.dataSource.read();
                } catch (e) {
                    console.log(e);
                }
            };

            $scope.getMyDrills = function () {
                $scope.isActivitesTab = true;
                $scope.isMyDrillTab = true;
                $scope._search.DrillActivityName = "";
                try {
                    $scope.activityDrillGrid.dataSource.read();
                } catch (e) {
                    console.log(e);
                }
            };

            $('#addProgramsBody').scroll(function () {
                var activiterWrapOffset = $('.activiterWrapDragSec').offset().top;
                var popupSlideOffset = $('.popupSlide').offset().top;
                var offsetDiff = activiterWrapOffset - popupSlideOffset;

                if (offsetDiff <= -100) {
                    $('#activitiesFixed').addClass('makePositionFixed');

                    if ($('#addProgramsCompExp i').hasClass('fa-expand')) {
                        $('.makePositionFixed').css({ 'top': '106px' });
                    } else {
                        $('.makePositionFixed').css({ 'top': '50px' });
                    }
                } else {
                    $('#activitiesFixed').removeClass('makePositionFixed');
                }
            });

            var dragPopupState = true;
            $(document).on('click', '.drag-popup', function (e) {
                e.stopPropagation();
            });
            $(document).on('click', '.drag-popup-save', function () {
                $(this).parent().fadeOut(400);
                dragPopupState = true;
            });
            $(document).on('click', '.click-popup', function (e) {
                if (dragPopupState) {
                    $(this).find('.drag-popup').fadeIn(400);
                    dragPopupState = false;
                }
                else {
                    $('.drag-popup').fadeOut(400);
                    dragPopupState = true;
                }
                e.stopPropagation();
            });
            $(document).on('click', 'body', function () {
                $('.drag-popup').fadeOut(400);
                dragPopupState = true;
            });

            $(document).on("click", "#clickTabEventInformation", function (e) {
                $(".thisTabs").hide();
                $(".TabEventInformation").show();
                $('.currents').removeClass('currents');
                $(this).addClass('currents');
            });
            $(document).on("click", "#clickTabInvitees", function (e) {
                $(".thisTabs").hide();
                $(".TabInvitees").show();
                $('.currents').removeClass('currents');
                $(this).addClass('currents');
            });

        }]);

    module.controller('ActivityPreviewCtrl', ['$scope', 'API', '$timeout', 'FileService', 'blockUI', '$http', '$rootScope',
        function ($scope, API, $timeout, FileService, blockUI, $http, $rootScope) {

            $scope._activity = {};
            $scope._tempActivitySportId = 0;

            var _media = {};

            var resetMedia = function () {
                _media = {
                    videos: [],
                    videoUrls: [],
                    images: [],
                    documents: []
                }
            };
            resetMedia();

            $scope.$on('ActivityPreview', function (event, ptActivityId, activityId) {

                if (ptActivityId) {
                    $scope._previewActivity(ptActivityId, activityId);
                }
            });

            $rootScope.rs_ActivityPreview = function (ptActivityId, activityId) {
                if (ptActivityId) {
                    $scope._previewActivity(ptActivityId, activityId);
                }
            };

            // Populate media files in view format/structure
            var populateMediaFiles = function () {
                resetMedia();

                if ($scope._activity.VideoPath && $scope._activity.VideoPath.length) {
                    var videoPaths = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", false);
                    var videoUrls = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", true);

                    if (videoPaths) {
                        for (var i = 0; i < videoPaths.length; i++) {
                            _media.videos.push({
                                name: videoPaths[i].FileName,
                                extension: videoPaths[i].FileExtension,
                                size: videoPaths[i].FileSizeInBytes
                            });
                        }
                    }

                    if (videoUrls) {
                        for (var i = 0; i < videoUrls.length; i++) {
                            _media.videoUrls.push({
                                fileTitle: videoUrls[i].FileTitle,
                                fileUrl: videoUrls[i].FileUrl
                            });
                        }
                    }
                }

                if ($scope._activity.ImagePath && $scope._activity.ImagePath.length) {
                    for (var i = 0; i < $scope._activity.ImagePath.length; i++) {
                        _media.images.push({
                            name: $scope._activity.ImagePath[i].FileName,
                            extension: $scope._activity.ImagePath[i].FileExtension,
                            size: $scope._activity.ImagePath[i].FileSizeInBytes
                        });
                    }
                }
                if ($scope._activity.InstructionFilePath && $scope._activity.InstructionFilePath.length) {
                    for (var i = 0; i < $scope._activity.InstructionFilePath.length; i++) {
                        _media.documents.push({
                            name: $scope._activity.InstructionFilePath[i].FileName,
                            extension: $scope._activity.InstructionFilePath[i].FileExtension,
                            size: $scope._activity.InstructionFilePath[i].FileSizeInBytes
                        });
                    }
                }
            }

            $scope._previewActivity = function (ptActivityId, acitivityId) {

                if (ptActivityId) {
                    //API.get('/activitybuilder/getdetails/' + acitivityId).then(function (data) {
                    API.get('/activitybuilder/ProgramTemplateActivityGetDetails/' + ptActivityId).then(function (data) {
                        //console.log(data);
                        if (data && data.Data) {

                            $scope._tempActivitySportId = 0;
                            if (data["Data"].ActivitySportIds && data["Data"].ActivitySportIds.length > 0) {
                                $scope._tempActivitySportId = data["Data"].ActivitySportIds[0];
                            }

                            data["Data"].ActivityAgeGroupIds = (data["Data"].ActivityAgeGroupIds === null) ? [] : data["Data"].ActivityAgeGroupIds;

                            $scope._activity = data["Data"];
                            populateMediaFiles();

                            $timeout(function () {
                                global.slideModalShow("#previewActivity", '.page-header', '', { 'z-index': '10099' });
                            }, 200);
                        }

                    });
                }
            };

            //youtube player
            $scope.openVideoPlayer = function (youtubeURL) {
                //  alert('ActivityPreviewCtrl');
                if (youtubeURL && youtubeURL.indexOf("youtube.com") > -1) {
                    //$scope.$broadcast('callPlayYoutubeVideoCtrl', { ProfileVideoURL: youtubeURL });
                    $rootScope.urlLink(youtubeURL);
                    return;
                } else {
                    window.open(youtubeURL, '_blank');
                    return;
                }
            };

            var _tempVideoPath = "";
            $scope.loadVideo = function (videos) {
                if (videos !== null && videos.length > 0) {
                    _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + videos[0].ActivityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);

                    $("#videoPreview").append(videlem);

                    //$('video source').prop("src", _tempVideoPath);
                    //$("#programBuilderVideo").modal("show");
                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                }
            }

            $scope.downloadPDF = function (files) {
                if (files !== null && files.length > 0) {
                    FileService.download("/activitybuilder/getfile/" + files[0].ActivityFileId, files[0].FileName);
                }
            }

            $scope.previewImages = function (images) {
                var imgs = [];
                blockUI.start();
                for (var i = 0; i < images.length; i++) {
                    $http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId).then(function (response) {
                        if (response.status == 200) {
                            imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
                            if (i === images.length) {
                                $.fancybox.open(imgs,
                                    {
                                        helpers: {
                                            thumbs: {
                                                width: 75,
                                                height: 50
                                            }
                                        }
                                    });
                                blockUI.stop();
                            }
                        }
                    });
                }
            }

            $scope.loadOneVideo = function (activityFileId) {
                if (activityFileId > 0) {
                    _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + activityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);

                    $("#videoPreview").append(videlem);
                    //$("#videoPlayerModal").modal("show");

                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');



                }
            }

            /* for video slider*/
            $scope.programBuilderVideoCloseBtn = function (e) {
                global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                $('#videoPreview video').detach();
                $('#programBuilderVideo.popupSlide').removeAttr('size');
            };

            $scope.programBuilderVideoCompExp = function () {
                global.slideModalMinMax('#programBuilderVideo', '.page-header');
            };


            $scope.downloadOnePDF = function (file) {
                if (file) {
                    FileService.download("/activitybuilder/getfile/" + file.ActivityFileId, file.FileName);
                }
            }

            $scope.previewOneImage = function (activityFileId) {
                blockUI.start();
                $http.get(apiURL + "/activitybuilder/getimage/" + activityFileId).then(function (response) {
                    if (response.status == 200) {
                        $.fancybox.open({ href: "data:image/jpg;base64," + response.data.Data });
                    }
                    blockUI.stop();
                });
            }

            $scope.previewActivityCloseBtn = function (e) {
                global.slideModalShow('#previewActivity', '.page-header');
                $('#previewActivity.popupSlide').removeAttr('size');
            };

            $scope.previewActivityCompExp = function () {
                global.slideModalMinMax('#previewActivity', '.page-header');
            };

            global.sliderResize();

        }]);

    module.controller('ProgramPreviewCtrl', ['$scope', '$compile', 'API', '$http', '$timeout', 'FileService', 'blockUI', '$rootScope', 'localStorageService',
        function ($scope, $compile, API, $http, $timeout, FileService, blockUI, $rootScope, localStorageService) {

            $scope._tempPBSportId = 0;
            $scope._program = {};
            var _orgId = 0;
            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = parseInt(localStorage._OrgId);
            }

            //Sports
            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage._UserType == 'Coach') {
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = localStorage._OrgSportsId;
                    $scope._sportsName = localStorage._OrgSportsName;
                }
            }
            else if (localStorage._UserType == 'Player') {
                if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                    _sportsID = localStorage._SelectedSportsId;
                    $scope._sportsName = localStorage._SelectedSportsName;
                }
            }

            // if parent 
            if (localStorage._UserType) {
                $scope._userType = localStorage._UserType;
            }
            var _selectedChildUserId = 0;
            var _isParent = false;
            if ($scope._userType === "Parent") {
                _isParent = true;
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
            }


            var _media = {};

            var resetMedia = function () {
                _media = {
                    videos: [],
                    videoUrls: [],
                    images: [],
                    documents: []
                }
            };
            resetMedia();

            var initProgramModel = function () {
                $scope._program = {
                    PBTemplateId: 0,
                    PBTemplateName: "",
                    ProgramTypeId: 0,
                    Description: "",
                    SportsIds: 0,
                    ActivityGroupIds: [],
                    PBSkillLevelId: 0,
                    AgeGroupIds: 0,
                    PBCategoryId: 0,
                    MinimumAge: 10,
                    SecurityType: "PR",
                    Price: 0,
                    CanMakeCopy: false,
                    ActivityGroup: null,
                    Notes: "",
                    OrganizationId: _orgId,
                    IsPublished: true,
                    UseScore: false
                };
                $scope.isPBSports = false;
                $scope._tempPBSportId = 0;
            }

            initProgramModel();

            $scope._lookupP = {
                ActivityGroups: []
            };

            $scope.actListMaster = [];
            $scope.activeTab = null;
            $scope.tabs = [];

            var getLookupForActivity = function () {
                API.get('/Ddl/GetActivityInitLookups').then(function (data) {
                    if (data !== null) {
                        $scope._lookupA = data;
                    }
                });
            };

            var getAgeLevelLookup = function () {
                API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
                    $scope._lookupAgeGroups = data['AGEGROUP'];
                    $scope.AgeGroupsMultiSelect = global.addItemIsCheckedAndReturnList(data["AGEGROUP"]);
                });
            };

            $scope.$on('ProgramPreview', function (event, programObj) {
                // alert('called');
                if (programObj.PBTemplateId && programObj.PBTemplateId !== '0') {
                    getLookupForActivity();
                    getLookupForProgram();
                    getAgeLevelLookup();
                    $scope._previewPrograms(programObj.PBTemplateId);
                }
                else {
                    alert("Program template not found.");
                }
            });

            var getLookupForProgram = function () {
                API.get("/ProgramBuilder/GetPBInitLookups").then(function (data) {
                    $scope._lookupP = data;
                });
            };

            $scope.onTabClickFromPBDetail = function (id) {
                var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', id);
                $scope.activeTab = $scope.tabs[tabIndex];

                $timeout(function () {
                    $(".act-tab-detail").removeClass("current");
                    $("#tabs\\_" + id).addClass("current");
                }, 10);
            };

            $scope.getMeasurementTypeById = function (id) {
                if (id) {
                    return global.getMatchedPropertyByProperty($scope._lookupA.MeasurementTypes, 'Id', id, 'Value');
                }
                else {
                    return '';
                }
            };

            $scope.getMeasurementUnitById = function (id) {
                if (id) {
                    return global.getMatchedPropertyByProperty($scope._lookupP.MeasurementUnits, 'Id', id, 'Value');
                }
                else {
                    return '';
                }
            };

            // Populate media files in view format/structure
            var populateMediaFiles = function () {
                resetMedia();

                if ($scope._activity.VideoPath && $scope._activity.VideoPath.length) {
                    var videoPaths = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", false);
                    var videoUrls = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", true);

                    if (videoPaths) {
                        for (var i = 0; i < videoPaths.length; i++) {
                            _media.videos.push({
                                name: videoPaths[i].FileName,
                                extension: videoPaths[i].FileExtension,
                                size: videoPaths[i].FileSizeInBytes
                            });
                        }
                    }

                    if (videoUrls) {
                        for (var i = 0; i < videoUrls.length; i++) {
                            _media.videoUrls.push({
                                fileTitle: videoUrls[i].FileTitle,
                                fileUrl: videoUrls[i].FileUrl
                            });
                        }
                    }
                }

                if ($scope._activity.ImagePath && $scope._activity.ImagePath.length) {
                    for (var i = 0; i < $scope._activity.ImagePath.length; i++) {
                        _media.images.push({
                            name: $scope._activity.ImagePath[i].FileName,
                            extension: $scope._activity.ImagePath[i].FileExtension,
                            size: $scope._activity.ImagePath[i].FileSizeInBytes
                        });
                    }
                }
                if ($scope._activity.InstructionFilePath && $scope._activity.InstructionFilePath.length) {
                    for (var i = 0; i < $scope._activity.InstructionFilePath.length; i++) {
                        _media.documents.push({
                            name: $scope._activity.InstructionFilePath[i].FileName,
                            extension: $scope._activity.InstructionFilePath[i].FileExtension,
                            size: $scope._activity.InstructionFilePath[i].FileSizeInBytes
                        });
                    }
                }
            }

            //youtube player
            $scope.openVideoPlayer = function (youtubeURL) {

                if (youtubeURL && youtubeURL.indexOf("youtube.com") > -1) {
                    //$scope.$broadcast('callPlayYoutubeVideoCtrl', { ProfileVideoURL: youtubeURL });
                    $rootScope.urlLink(youtubeURL);
                    return;
                } else {
                    window.open(youtubeURL, '_blank');
                    return;
                }
            };

            var _tempVideoPath = "";
            $scope.loadVideo = function (videos) {
                if (videos !== null && videos.length > 0) {
                    _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + videos[0].ActivityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);

                    $("#videoPreview").append(videlem);

                    //$('video source').prop("src", _tempVideoPath);
                    //$("#videoPlayerModal").modal("show");
                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                }
            }

            $scope.downloadPDF = function (files) {
                if (files !== null && files.length > 0) {
                    FileService.download("/activitybuilder/getfile/" + files[0].ActivityFileId, files[0].FileName);
                }
            }

            $scope.previewImages = function (images) {
                var imgs = [];
                blockUI.start();
                for (var i = 0; i < images.length; i++) {
                    $http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId).then(function (response) {
                        if (response.status == 200) {
                            imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
                            if (i === images.length) {
                                $.fancybox.open(imgs,
                                    {
                                        helpers: {
                                            thumbs: {
                                                width: 75,
                                                height: 50
                                            }
                                        }
                                    });
                                blockUI.stop();
                            }
                        }
                    });
                }
            }

            $scope.loadOneVideo = function (activityFileId) {
                if (activityFileId > 0) {
                    _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + activityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);

                    $("#videoPreview").append(videlem);
                    //$("#videoPlayerModal").modal("show");
                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                }
            }

            $scope.downloadOnePDF = function (file) {
                if (file) {
                    FileService.download("/activitybuilder/getfile/" + file.ActivityFileId, file.FileName);
                }
            }

            $scope.previewOneImage = function (activityFileId) {
                blockUI.start();
                $http.get(apiURL + "/activitybuilder/getimage/" + activityFileId).then(function (response) {
                    if (response.status == 200) {
                        $.fancybox.open({ href: "data:image/jpg;base64," + response.data.Data });
                    }
                    blockUI.stop();
                });
            }

            $scope._previewPrograms = function (id) {
                if (id === undefined || id === null || id === 0) {
                    return;
                }
                var url = '/programbuilder/getdetails/' + id;

                if (_isParent) {
                    url = '/programbuilder/getdetails/' + id + '/false' + '/' + _selectedChildUserId;
                }
                API.get(url).then(function (data) {
                    //console.log(data);
                    if (data !== undefined && data !== null) {
                        if (data["Data"].SportsIds !== undefined && data["Data"].SportsIds !== null && data["Data"].SportsIds.length > 0) {
                            $scope._tempPBSportId = data["Data"].SportsIds[0];
                            $scope.isPBSports = true;
                        }
                        else {
                            $scope._tempPBSportId = 0;
                        }
                        //$scope.getPBActivityGroupsBySports();

                        $scope._program = data["Data"];

                        // show activities json accordingly
                        var pbaJson = $scope._program.ActivitiesJson;
                        $scope.tabs = [];
                        var tempTabs = [];
                        if (pbaJson !== null && pbaJson.length > 0) {
                            for (var i = 0; i < pbaJson.length; i++) {
                                tempTabs.push({
                                    ActivityGroupId: pbaJson[i].ActivityGroupId,
                                    ActivityGroupName: pbaJson[i].ActivityGroupName,
                                    SituationCount: pbaJson[i].SituationCount,
                                    ActivityCount: pbaJson[i].ActivityCount,
                                    Situation: [],
                                    Duration: pbaJson[i].Duration
                                });
                                for (var j = 0; j < pbaJson[i].SituationCount; j++) {
                                    if (j < pbaJson[i].Situations.length) {
                                        tempTabs[i].Situation.push({
                                            SituationName: pbaJson[i].Situations[j].SituationName,
                                            Activity: []
                                        });
                                        for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
                                            tempTabs[i].Situation[j].Activity.push([]);
                                        }
                                        for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
                                            if (pbaJson[i].Situations[j].Activities[k]) {
                                                tempTabs[i].Situation[j].Activity[pbaJson[i].Situations[j].Activities[k].DisplayOrder].push({
                                                    PBActivityId: pbaJson[i].Situations[j].Activities[k].ActivityId,
                                                    PBTemplateActivityId: pbaJson[i].Situations[j].Activities[k].PBTemplateActivityId,
                                                    ActivityName: pbaJson[i].Situations[j].Activities[k].ActivityName,
                                                    MeasurementTypeId: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId,
                                                    MeasurementUnitId: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId,
                                                    MeasurementTypeId2: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId2,
                                                    MeasurementUnitId2: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId2,
                                                    MeasurementTypeId3: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId3,
                                                    MeasurementUnitId3: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId3,
                                                    IsAccuracyRequired: pbaJson[i].Situations[j].Activities[k].IsAccuracyRequired,
                                                    IsEvaluationRequired: pbaJson[i].Situations[j].Activities[k].IsEvaluationRequired,
                                                    DisplayOrder: pbaJson[i].Situations[j].Activities[k].DisplayOrder,
                                                    SuggestedDuration: pbaJson[i].Situations[j].Activities[k].ActivityDuration,
                                                    VideoPath: pbaJson[i].Situations[j].Activities[k].VideoPath,
                                                    ImagePath: pbaJson[i].Situations[j].Activities[k].ImagePath,
                                                    InstructionFilePath: pbaJson[i].Situations[j].Activities[k].InstructionFilePath,
                                                    TotalSets: pbaJson[i].Situations[j].Activities[k].TotalSets,
                                                    TotalReps: pbaJson[i].Situations[j].Activities[k].TotalReps,
                                                    Tempo: pbaJson[i].Situations[j].Activities[k].Tempo,
                                                    UseSet: pbaJson[i].Situations[j].Activities[k].UseSet,
                                                    AllowMultiRepsMeasurement: pbaJson[i].Situations[j].Activities[k].AllowMultiRepsMeasurement

                                                });
                                            }
                                        }
                                    }
                                }
                            }

                            $scope.tabs = tempTabs;
                            //getActivityInPB();
                            $scope.onTabClickFromPBDetail($scope.tabs[0].ActivityGroupId);

                        }

                        $timeout(function () {
                            global.slideModalShow("#previewPrograms", '.page-header');
                        }, 10);
                    }

                });
            };

            $scope.previewProgramsCloseBtn = function (e) {
                initProgramModel();
                $('#situations-container').html('');
                $scope.tabs = [];
                global.slideModalShow('#previewPrograms', '.page-header');
                $('#previewPrograms.popupSlide').removeAttr('size');
            };

            $scope.previewProgramsCompExp = function () {
                global.slideModalMinMax('#previewPrograms', '.page-header');
            };

            /* for video slider*/
            $scope.programBuilderVideoCloseBtn = function (e) {
                global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                $('#videoPreview video').detach();
                $('#programBuilderVideo.popupSlide').removeAttr('size');
            };

            $scope.programBuilderVideoCompExp = function () {
                global.slideModalMinMax('#programBuilderVideo', '.page-header');
            };

            $('#addProgramsBody').scroll(function () {
                var activiterWrapOffset = $('.activiterWrapDragSec').offset().top;
                var popupSlideOffset = $('.popupSlide').offset().top;
                var offsetDiff = activiterWrapOffset - popupSlideOffset;

                if (offsetDiff <= -100) {
                    $('#activitiesFixed').addClass('makePositionFixed');

                    if ($('#addProgramsCompExp i').hasClass('fa-expand')) {
                        $('.makePositionFixed').css({ 'top': '106px' });
                    } else {
                        $('.makePositionFixed').css({ 'top': '50px' });
                    }
                } else {
                    $('#activitiesFixed').removeClass('makePositionFixed');
                }
            });

            global.sliderResize();

        }]);

})(angular.module('ProgramBuilderModule', []));