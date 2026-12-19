

function cutoffDate(days, months, years) {
	var date = new Date();
	date.setDate(date.getDate() + days);
	date.setMonth(date.getMonth() + months);
	date.setFullYear(date.getFullYear() + years);
	return date;
}

(function (module) {

    module.controller('OrgSeasonTeamCtrl', ['$scope', 'API', '$window', '$timeout', function ($scope, API, $window, $timeout) {

        $window.document.title = "Team Management";

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }
        var _orgSeasonId = 0;
        if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
            _orgSeasonId = parseInt(localStorage['_OrgSeasonId']);
        }

        var isMobNTab = window.global.isTabOrMobile;

        if (isMobNTab) {
            $scope.isTabNMob = true;
        }
        else {
            $scope.isTabNMob = false;
        }

        var _licenseTypeLookUpName = localStorage._LicenseType;
        $scope._licenseTypeName = "";
        if (_licenseTypeLookUpName == "teamlicense") {
            $scope._licenseTypeName = "Team License";
        }
        else if (_licenseTypeLookUpName == "enterprise") {
            $scope._licenseTypeName = "Enterprise";
        }
        else if (_licenseTypeLookUpName == "premium") {
            $scope._licenseTypeName = "Premium";
        }
        else {
            $scope._licenseTypeName = "";
        }

        $scope._currentLicenseTypeDetail = {
            licenseTypeLookUpName: _licenseTypeLookUpName,
            licenseTypeName: $scope._licenseTypeName,
            totalTeamsLimit: "",
            remainingTeamsQuota: ""
        };


        $scope.isShowMessage = false;

        $scope._seasonTeam = {};
        $scope._seasonTeamList = [];
        $scope._seasonTeamLookup = {};
        $scope._currentPlayingCategory = '';
        $scope._searchSeasonTeam = {
            Year: '',
            SeasonId: _orgSeasonId,
            Season: ''
        };
        $scope._searchParams = {
            //SeasonYear: '',
            SeasonId: _orgSeasonId,
            SeasonName: ''
        };
        $scope._lookupSeasonList = [];
        $scope.seasonStartEnd = '';
        var dummyImage = baseURL + '/Content/images/dummy-profile-img.png';
        $scope._orgRole = '';
        $scope._seasonTeamModalTitle = 'Add Team Information';
        var currentYear = new Date().getFullYear();
        $scope.governingOrg = localStorage['_GoverningOrg'];

        var _sportsID = 0;
        var _sportsName = '';
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = parseInt(localStorage._OrgSportsId);
            _sportsName = localStorage._OrgSportsName;
        }

        $scope.isAllSeason = false;
        var sportsNameLower = _sportsName.toLowerCase();
        $scope.CutoffYear = null;

        var loadLookUpList = function (isInit) {

            API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=ALL').then(function (data) {
                //$scope._seasonTeamLookup = data;
                $scope._seasonTeamLookup = {
                    YEARLIST: data.YEARLIST,
                    PLAYINGCATEGORY: data.PLAYINGCATEGORY,
                    TEAMTYPE: data.TEAMTYPE,
                    TEAMSKILLLEVEL: data.TEAMSKILLLEVEL,
                    AGELEVEL: data.AGELEVEL,
                    AGELEVELWITHSPORTS: data.AGELEVELWITHSPORTS,
                    SPORTSPOSITION: data.SPORTSPOSITION,
                    ORGSPONSER: data.ORGSPONSER
                };
                var tempPlayingCategory = data['PLAYINGCATEGORY'];
                $scope._seasonTeamLookup['PLAYINGCATEGORY'] = [];
                $scope._seasonTeamLookup['PLAYINGCATEGORY'].push({ Id: -1, Value: 'Add New Playing Category' });
                for (var i = 0; i < tempPlayingCategory.length; i++) {
                    $scope._seasonTeamLookup['PLAYINGCATEGORY'].push(tempPlayingCategory[i]);
                }
            });
        };

        $scope.seasonTeamGridOptions = {

            dataSource: {
                schema: {
                    data: function (data) {
                        return data["SeasonTeamList"];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords;
                    }
                },
                transport: {
                    read: function (e) {

                        if ($scope._searchParams.SeasonId && $scope._searchParams.SeasonId !== '0') {
                            var dir = "";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var requestData = {
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                OrganizationId: _orgId,
                                Direction: dir,
                                Field: field,
                                //SeasonYear: $scope._searchParams.SeasonYear,
                                SeasonId: $scope._searchParams.SeasonId
                            };
                            API.getWithParams('/organization/getorgseasonteams', requestData, { ShowLoader: true }).then(function (data) {
                                if (data.Data !== undefined && data.Data !== null) {

                                    if ($scope._currentLicenseTypeDetail.licenseTypeLookUpName == "teamlicense") {
                                        $scope._currentLicenseTypeDetail.totalTeamsLimit = data.Data.TeamLicenseTeamDetails.TotalTeamsLimit;
                                        $scope._currentLicenseTypeDetail.remainingTeamsQuota = data.Data.TeamLicenseTeamDetails.RemainingTeamsQuota;
                                    }

                                    e.success(data.Data);
                                }
                            });
                        }
                        else {
                            console.log('No Season selected');
                            e.success({ SeasonTeamList: [], Pagination: { TotalRecords: 0 } });
                        }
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
            sortable: true,
            groupable: false,
            pageSize: 20,
            columns: [
                { field: "SeasonTeamName", title: "Manage Roster", width: 240, headerTemplate: '<span kendo-tooltip k-content="\'Manage Roster\'">Manage Roster</span>' },
                { field: "Gender", title: "Gender", width: 60, headerTemplate: '<span kendo-tooltip k-content="\'Gender\'">Gender</span>' },
                { field: "TeamTypeName", title: "Team Type", width: 120, headerTemplate: '<span kendo-tooltip k-content="\'Team Type\'">Team Type</span>' },
                { field: "PlayingCategoryName", title: "Playing Category", width: 120, headerTemplate: '<span kendo-tooltip k-content="\'playing Category\'">Playing Category</span>' },
                { field: "TeamColor", title: "Color", width: 50, headerTemplate: '<span kendo-tooltip k-content="\'Color\'">Color</span>' },
                { field: "CoachName", title: "Coach", width: 210, headerTemplate: '<span kendo-tooltip k-content="\'Coach Name\'">Coach Name</span>' },
                { field: "League", title: "League", width: 100, headerTemplate: '<span kendo-tooltip k-content="\'League\'">League</span>' },
                { field: "IsActive", title: "Active", width: 60, headerTemplate: '<span kendo-tooltip k-content="\'Active\'">Active</span>' },
                { field: "RosterStatus", title: "Roster Status", width: 100, headerTemplate: '<span kendo-tooltip k-content="\'Roster Status\'">Roster Status</span>' },
                { field: "", title: "Actions", width: 230 }
            ],
            rowTemplate: function (dataItem) {
                var template = '';
                var img = dataItem.RosterPhoto;
                if (dataItem.RosterPhoto === null || dataItem.RosterPhoto === "") {
                    img = baseURL + "/Content/assets/images/ppn/user.jpg";
                }
                template = "<tr><td>";
                if (dataItem.CanEdit) {
                    //  template += "<a href='" + baseURL + "/Organization/TeamRoster/{{dataItem.SeasonTeamId}}'>";
                    if (_sportsName === 'soccer') {
                        template += "<a href='" + baseURL + "/admin-c#/teamrostersoccer?seasonTeamId={{dataItem.SeasonTeamId}}&seasonId={{_searchParams.SeasonId}}'>";
                    }
                    else if (_sportsName === 'baseball') {
                        template += "<a href='" + baseURL + "/admin-c#/teamroster?seasonTeamId={{dataItem.SeasonTeamId}}&seasonId={{_searchParams.SeasonId}}'>";
                    }
                    else if (_sportsName === 'hockey') {
                        template += "<a href='" + baseURL + "/admin-c#/teamrosterhockey?seasonTeamId={{dataItem.SeasonTeamId}}&seasonId={{_searchParams.SeasonId}}'>";
                    }
                    else if (_sportsName === 'softball') {
                        template += "<a href='" + baseURL + "/admin-c#/teamrostersoftball?seasonTeamId={{dataItem.SeasonTeamId}}&seasonId={{_searchParams.SeasonId}}'>";
                    }
                    else {
                        template += "<a class='clearfix' href='" + baseURL + "/admin-c#/teamrostergeneral?seasonTeamId={{dataItem.SeasonTeamId}}&seasonId={{_searchParams.SeasonId}}'>";
                    }
                }
                template += "<img class='img-thumbnail pull-left' src='" + img + "' alt='' width='40' style='margin-right:5px;width:40px'></img><span class='pull-left' style='width:80%'>{{dataItem.SeasonTeamName}} ({{dataItem.PlayerCount}})</span>";
                if (dataItem.CanEdit) {
                    template += "</a>";
                }
                template += "</td>" +
                    "<td class='text-center'>{{dataItem.Gender}}</td>" +
                    "<td>{{dataItem.TeamTypeName}}" + "<br>" + "<i class='fa fa-print' style='max-width:75px !important'  title='Print Team Uniform Report' ng-click='printTeamRosterUniform(dataItem.SeasonTeamId, dataItem.CanEdit)' ng-if='dataItem.CanEdit' permission-check permission-name='TeamRosterPrint'> Uniform</i>"+"</td>" +
                    "<td>{{dataItem.PlayingCategoryName}}</td>" +
                    "<td class='text-center'><span class='evaluation' style='background-color: " + dataItem.TeamColor + "'></span></td>" +
                    "<td ng-click='getCoachPublicProfile(dataItem.UserId)'><a href='javascript:void(0)'>{{dataItem.CoachName}}</a></td>" +
                    "<td>{{dataItem.League}}</td>" +
                    "<td>{{dataItem.IsActive==true ? 'YES' : 'NO'}}</span></td>" +
                    "<td>{{dataItem.RosterStatus}}</td>" +
                    "<td><i class='fa fa-pencil' title='Edit' ng-click='_editSeasonTeam(dataItem)' ng-if='_hasEditAccess'> Edit</i>" +
                    "<i class='fa fa-trash' title='Delete' ng-click='_deleteSeasonTeam(dataItem.SeasonTeamId)' ng-if='_hasEditAccess'> Delete</i>" +
                    "<i class='fa fa-print' title='Print' ng-click='printTeamRoster(dataItem.SeasonTeamId, dataItem.CanEdit)' ng-if='dataItem.CanEdit' permission-check permission-name='TeamRosterPrint'> Print</i></td>" +
                    "</tr>";

                return template;
            }
        };

        //function daysInThisMonth() {
        //    var now = new Date();
        //    return new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate();
        //}
        //alert(daysInThisMonth());


        $scope._getAllSeason = function (isAllSeasonFlag) {

            if (isAllSeasonFlag) {
                var params = {
                    Page: '',
                    PageSize: '',
                    Id: _orgId,
                    Dir: '',
                    Field: '',
                    ShowAll: true
                };
                API.getWithParams('/organization/getorgseason', params).then(function (data) {

                    if (data.Data.length > 0) {
                        $scope._lookupSeasonList = [];
                        //  $scope._seasonTeamLookup.SEASONLIST = data.Data;
                        $scope._lookupSeasonList = data.Data;

                        if (_orgSeasonId && _orgSeasonId !== '0') {
                            var tempSeason = global.getMatchedPropertyByProperty($scope._lookupSeasonList, 'SeasonId', _orgSeasonId, null);
                            if (tempSeason !== null) {
                                $scope._searchParams['SeasonId'] = _orgSeasonId;
                            }
                        }
                        else {
                            $scope._searchParams['SeasonId'] = $scope._lookupSeasonList[0].SeasonId;
                        }

                        $scope.reloadSeasonTeamList();
                    }

                });
            } else {
                getOrgSeasonList(true);
                // $scope.reloadSeasonTeamList();
            }


        };

        $scope.reloadSeasonTeamList = function () {
            //try { $scope.seasonTeamGridKendo.dataSource.read(); } catch (e) { console.log(e); }
            try { $('#seasonTeamGridKendo').data('kendoGrid').dataSource.read(); } catch (e) { console.log(e); }
        };

        var getOrgSeasonList = function (isInit) {
            $scope._seasonTeamLookup.SEASONLIST = [];
            API.get('/Organization/getcurrentfutureorgseason/' + _orgId).then(function (data) {

                if (data.Data.length > 0) {
                    $scope._seasonTeamLookup.SEASONLIST = data.Data;
                    $scope._lookupSeasonList = data.Data;
                    if (isInit) {
                        if (_orgSeasonId && _orgSeasonId !== '0') {
                            var tempSeason = global.getMatchedPropertyByProperty($scope._lookupSeasonList, 'SeasonId', _orgSeasonId, null);
                            if (tempSeason !== null) {
                                $scope._searchParams['SeasonId'] = _orgSeasonId;
                            }
                        }
                        else {
                            $scope._searchParams['SeasonId'] = $scope._lookupSeasonList[0].SeasonId;
                        }
                        //getSeasonTeamList();
                        $scope.reloadSeasonTeamList();
                    }
                } else {
                    $scope._lookupSeasonList = [];
                    $scope.isShowMessage = true;
                }

            });

        };

        $scope._hasEditAccess = false;
        if (_orgId && _orgId !== '0') {
            try {
                $scope._orgRole = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_Roles'])['ROLELIST'], 'OrganizationId', localStorage['_OrgId'], 'RoleName');
                $scope._hasEditAccess = ($scope._orgRole.toLowerCase() === 'org_admin' || $scope._orgRole.toLowerCase() === 'org_executive');
            } catch (e) {
                //console.log(e);
            }

            loadLookUpList(true);
            getOrgSeasonList(true);
        }

        $scope._copySearch = {};
        $scope._copySearchSeasonTeams = [];

        var clearCopySeasonTeamCheckboxes = function () {
            if ($scope._copySearchSeasonTeams && $scope._copySearchSeasonTeams.length > 0) {
                for (var i = 0; i < $scope._copySearchSeasonTeams.length; i++) {
                    $scope._copySearchSeasonTeams[i].dummyCheckBox = false;
                }
            }

        };

        $scope.getCopySeasonTeamList = function () {

            API.get('/organization/GetTeamSelectBySeasonId/' + $scope._copySearch.SeasonId).then(function (data) {

                if (data.Data) {
                    $scope._copySearchSeasonTeams = data.Data;
                    clearCopySeasonTeamCheckboxes();
                    $scope._copySearch.SeasonTeamList = [];
                }
            });
        };

        $scope._addSeasonTeam = function () {
            if ($scope._orgRole.toLowerCase() === 'org_admin' || $scope._orgRole.toLowerCase() === 'org_executive') {
                $scope._seasonTeam = {
                    OrganizationId: _orgId,
                    SeasonTeamId: 0,
                    SeasonTeamName: '',
                    SportsId: _sportsID,
                    DivisionId: 0,
                    PlayingCategoryId: 0,//($scope._seasonTeamLookup.PLAYINGCATEGORY.length > 1) ? $scope._seasonTeamLookup.PLAYINGCATEGORY[0].Id : 0,
                    TeamTypeId: ($scope._seasonTeamLookup['TEAMTYPE'].length > 0) ? $scope._seasonTeamLookup['TEAMTYPE'][0].Id : '',
                    IsActive: true,
                    AllowToUseStat: true,
                    Gender: 'M',
                    TeamColor: '#000000',
                    ReplicateNo: 0,
                    League: '',
                    //SeasonYear: $scope._searchParams.SeasonYear,
                    SeasonId: $scope._searchParams.SeasonId,
                    CutoffMonth: null,
                    CutoffDay: null,
                    CutoffDate: null

				};
				$scope.CutoffYear = null;
                $scope._seasonTeamModalTitle = 'Add Team Information';
                $("#seasonTeamModal").modal('show');
                setDefaultCuttOffSetting();
            }
            else {
                alert('You don\'t have permission for this.');
            }
        };

        $scope._editSeasonTeam = function (seasonTeam) {
            if (seasonTeam.UptoAge !== 100) {
                $scope.CutoffYear = cutoffDate(0, 0, -seasonTeam.UptoAge);
            }
            if ($scope._hasEditAccess) {
                $scope._seasonTeam = {
                    OrganizationId: localStorage._OrgId,
                    SeasonTeamId: seasonTeam.SeasonTeamId,
                    SeasonTeamName: seasonTeam.SeasonTeamName,
                    SportsId: _sportsID,
                    DivisionId: 0,
                    PlayingCategoryId: seasonTeam.PlayingCategoryId,
                    TeamTypeId: seasonTeam.TeamTypeId,
                    IsActive: seasonTeam.IsActive,
                    AllowToUseStat: seasonTeam.AllowToUseStat,
                    Gender: seasonTeam.Gender,
                    TeamColor: seasonTeam.TeamColor,
                    ReplicateNo: 0,
                    League: seasonTeam.League,
                    //SeasonYear: $scope._searchParams.SeasonYear,
                    SeasonId: $scope._searchParams.SeasonId,
                   // CutoffMonth: seasonTeam.CutoffMonth && seasonTeam.CutoffMonth !== null ? seasonTeam.CutoffMonth.toString() : null,
                    //CutoffDay: seasonTeam.CutoffDay && seasonTeam.CutoffDay !== null ? seasonTeam.CutoffDay : null
                    CutoffDate: seasonTeam.CutoffDate && seasonTeam.CutoffDate !== null ? seasonTeam.CutoffDate : null
                };
                $scope._seasonTeamModalTitle = 'Edit Team Information';
                $("#seasonTeamModal").modal('show');
            }
            else {
                alert('You don\'t have permission for this.');
            }
        };

        $scope._deleteSeasonTeam = function (seasonTeamId) {
            if ($scope._hasEditAccess) {
                if (confirm('Do you want to delete?')) {
                    API.delete('/organization/deleteorgseasonteam/' + seasonTeamId).then(function (data) {
                        //try { $scope.seasonTeamGrid.dataSource.read(); } catch (e) { }
                        $scope.reloadSeasonTeamList();
                    });
                }
            }
            else {
                alert('You don\'t have permission for this.');
            }
        };

        $scope._saveSeasonTeam = function () {
            if ($scope._orgRole.toLowerCase() === 'org_admin' || $scope._orgRole.toLowerCase() === 'org_executive') {
                //console.log($scope._seasonTeam);
                var isValidModel = true;
                if (isValidModel) {
                    API.post('/organization/OrgSeasonTeamSave', JSON.stringify($scope._seasonTeam)).then(function (data) {
                        $("#seasonTeamModal").modal('hide');
                        $scope._seasonTeam = {};
                        //try { $scope.seasonTeamGrid.dataSource.read(); } catch (e) { }
                        $scope.reloadSeasonTeamList();
                        //getSeasonTeamList();
                    });
                }
            }
            else {
                alert('You don\'t have permission for this.');
            }
        };

        $scope._searchSeasonTeam = function () {
        };

        $scope._addNewPlayingCategory = function () {
            $scope.CutoffYear = null;
            if ($scope._orgRole.toLowerCase() === 'org_admin' || $scope._orgRole.toLowerCase() === 'org_executive') {
                $scope._newPlayingCategory = {
                    OrganizationId: _orgId,
                    PlayingCategoryId: 0,
                    AgeGroupId: '',
                    TeamSkillLevelId: 0,
                    MinRosterSize: 10,
                    MaxRosterSize: 30,
                    IsActive: true
				};
				var uptoAgeData = global.getMatchedListByProperty($scope._seasonTeamLookup['PLAYINGCATEGORY'], 'Id', $scope._seasonTeam.PlayingCategoryId);
                var uptoAge = uptoAgeData[0].UptoAge;

                if (uptoAge !== 100) {
                    $scope.CutoffYear = cutoffDate(0, 0, -uptoAge);
                }

				$scope._currentPlayingCategory = '';
                if ($scope._seasonTeam.PlayingCategoryId === -1) {
                    $('#playingCategoryModal').modal('show');
                }
            }
            else {
                alert('You don\'t have permission for this.');
            }
        };

        $scope.generatePlayingCategory = function () {
            var concatPlayingCategory = '', tempSkillLevelName = "", ageLevelName = "";
            tempSkillLevelName = global.getMatchedPropertyById($scope._seasonTeamLookup.TEAMSKILLLEVEL, $scope._newPlayingCategory.TeamSkillLevelId, 'Value');
            if (!tempSkillLevelName) {
                tempSkillLevelName = '';
            }

            
            /*
            This is commented out as it because we cannot create teams for Professional organization type if this code is enabled
             
            if (tempSkillLevelName === 'Professional') {
                $scope._newPlayingCategory.AgeGroupId = "";
            }
            */

            if ($scope._newPlayingCategory.AgeGroupId) {
                ageLevelName = global.getMatchedPropertyById($scope._seasonTeamLookup.AGELEVEL, $scope._newPlayingCategory.AgeGroupId, 'ShortName');
                concatPlayingCategory = ageLevelName + ' - ' + tempSkillLevelName;
            }
            else {
                concatPlayingCategory = tempSkillLevelName;
            }

            $scope._currentPlayingCategory = concatPlayingCategory;
        };

        $scope._savePlayingCategory = function () {
            if ($scope._orgRole.toLowerCase() === 'org_admin' || $scope._orgRole.toLowerCase() === 'org_executive') {
                if ($scope._newPlayingCategory.AgeGroupId == 0) {
                    $scope._newPlayingCategory.AgeGroupId = '';
                }
                var isValid = true;
                if (isValid) {
                    API.post('/organization/OrgPlayingCategorySave', JSON.stringify($scope._newPlayingCategory)).then(function (data) {
                        $scope._seasonTeamLookup['PLAYINGCATEGORY'].push({ Id: data, Value: $scope._currentPlayingCategory });
                        $scope._seasonTeam.PlayingCategoryId = data;
                        $('#playingCategoryModal').modal('hide');
                    }, function (data) {
                        $('#playingCategoryModal').modal('show');
                        console.log('this should not be hidden');
                    });
                }
            }
            else {
                alert('You don\'t have permission for this.');
            }
        };

        $scope._copySeasonTeamsModal = function () {
            if ($scope._orgRole.toLowerCase() === 'org_admin' || $scope._orgRole.toLowerCase() === 'org_executive') {
                $('#copySeasonTeamModal').modal('show');
                API.get('/Organization/getpastorgseason/' + _orgId, { ShowLoader: true }).then(function (data) {

                    if (data.Data && data.Data.length > 0) {
                        $scope.orgSeasonListPast = data.Data;
                        //  $scope._copySearch.SeasonId = $scope.orgSeasonListPast[0].SeasonId;                    

                        $scope._copySearch = {
                            SeasonId: $scope.orgSeasonListPast[0].SeasonId,
                            SeasonTeamList: [],
                            CopyTeamMembers: false
                        };

                        clearCopySeasonTeamCheckboxes();
                        $('.copyChkbox').removeAttr("checked");
                        $scope.getCopySeasonTeamList();

                    } else {
                        $scope.orgSeasonListPast = [];
                    }

                });
            }
            else {
                alert('You don\'t have permission for this.');
            }

        };

        $scope._handleCheckboxCopySeasonTeam = function (id) {
            if ($scope._copySearch.SeasonTeamList.indexOf(id) !== -1) {
                $scope._copySearch.SeasonTeamList.splice($scope._copySearch.SeasonTeamList.indexOf(id), 1);
            }
            else {
                $scope._copySearch.SeasonTeamList.push(id);
            }
        };

        $scope._copySeasonTeams = function () {
            var copyObj = {
                //  SeasonYear: $scope._searchParams['SeasonYear'],
                SeasonId: $scope._searchParams['SeasonId'],
                SeasonTeamList: $scope._copySearch.SeasonTeamList,
                CopyTeamMembers: $scope._copySearch.CopyTeamMembers
            };
            var isValid = true;
            if (isValid) {

                API.post('/organization/OrgSeasonTeamCopy', JSON.stringify(copyObj)).then(function (data) {
                    $('#copySeasonTeamModal').modal('hide');
                    //try { $scope.seasonTeamGrid.dataSource.read(); } catch (e) { }
                    $scope.reloadSeasonTeamList();
                });
            }
        };

        var currentSeasonTeamId = 0;

        $scope.printTeamRoster = function (_seasonTeamId, canEditFlag) {

            if (canEditFlag) {
                if (_sportsName === 'baseball' || _sportsName === 'softball') {
                    // window.open(baseURL + '/admin-c#/teamrosterprint?seasonTeamId=' + _seasonTeamId, '_blank');
                    currentSeasonTeamId = _seasonTeamId;
                    $('#printOptionsModal').modal('show');
                }
                else if (_sportsName === 'soccer') {
                    window.open(baseURL + '/admin-c#/teamrostersoccerprint?seasonTeamId=' + _seasonTeamId, '_blank');
                }
                else if (_sportsName === 'hockey') {
                    window.open(baseURL + '/admin-c#/teamrosterhockeyprint?seasonTeamId=' + _seasonTeamId, '_blank');
                }
                else if (_sportsName === 'basketball') {
                    window.open(baseURL + '/admin-c#/teamrostergeneralprint?seasonTeamId=' + _seasonTeamId, '_blank');
                }
                else {
                    alert('We are working on it.');
                    return;
                }
            }
            else {
                alert("You don\'t have permission to access this.");
            }
        };

        $scope._printTeamRosterFromTeamManagement = function (optionName) {
            if (currentSeasonTeamId) {
                window.open(baseURL + '/admin-c#/' + optionName + '?seasonTeamId=' + currentSeasonTeamId, '_blank');
            }
            else {
                alert('Invalid game event');
            }
        };

        //Print Uniform Report
        $scope.printTeamRosterUniform = function (_seasonTeamId, canEditFlag) {

            if (canEditFlag) {
                window.open(baseURL + '/admin-c#/teamrosteruniformprint?seasonTeamId=' + _seasonTeamId, '_blank');
            }
            else {
                alert("You don\'t have permission to access this.");
            }
        };

        var setDefaultCuttOffSetting = function () {
            if (sportsNameLower === 'baseball' || _sportsName === 'softball') {

                $timeout(function () {
                    $scope._seasonTeam.CutoffMonth = '5';
                    $scope._seasonTeam.CutoffDay = 1;
                }, 500);


            } else {
                //$scope._seasonTeam.CutoffMonth = 1;
                //$scope._seasonTeam.CutoffDay = 1;
            }
        };



        $('#seasonTeamModal').on('hiden.bs.modal', function () {
            $('.modal-backdrop').remove();
        });
        global.sliderResize();

    }]);

})(angular.module('AdminCoachModuleSPA'));