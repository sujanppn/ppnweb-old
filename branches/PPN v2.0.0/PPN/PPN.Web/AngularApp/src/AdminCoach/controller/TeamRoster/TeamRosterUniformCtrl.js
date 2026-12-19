
(function (module) {

    // Team Roster Uniform Print
    module.controller('TeamRosterUniformCtrl', ['$scope', 'API', '$compile', '$location', function ($scope, API, $compile, $location) {

            var path;
            var _seasonTeamId;
            path = $location.search();

            $scope.tooltipTrigger = 'hover';
            $scope.isMobNTab = false;
            var isMobNTab = window.global.isTabOrMobile;

            if (isMobNTab) {
                $scope.isMobNTab = true;
                $scope.tooltipTrigger = 'click';
            }

            if (path !== null && typeof path.seasonTeamId !== 'undefined') {
                _seasonTeamId = path.seasonTeamId;
            }
            var _orgId = 0;
            var isPrintPage = false;

            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }
            else {
                location.assign(baseURL + '/admin-c#/organization?orgid=0');
            }

            if (window.location.href.indexOf('teamrosteruniformprint') > -1) {
                isPrintPage = true;
            }

            var _sportsID = 0;
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
            }

            $scope.totalUniformTypes = 0;

            /************************* Season Team Section *****************************/

            var dummyTeamLogoURL = baseURL + '/Content/images/dummy-team-img.jpg';
            $scope.dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
            $scope.editMode_SeasonTeam = false;
            $scope._rosterLookup = {};
            $scope._substituteCard = [];
            $scope._printLineupCard = [];
            $scope._printSubstituteCard = [];
            var notifyCoachList = [];

            $scope._coachListForPrint = [];

            $scope._roster = [];
            
            $scope.isOrgAdmin = false;
            try {
                var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                var currentOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(_orgId), null);
                if (currentOrg['RoleName'] === 'Org_Admin' || currentOrg['RoleName'] === 'Org_Executive') {
                    isOrgAdmin = true;
                    $scope.isOrgAdmin = true;
                }
            } catch (e) {
                console.log('Permission denied.');
            }

            $scope.toggleEditSeasonTeam = function () {
                $scope.editMode_SeasonTeam = (!$scope.editMode_SeasonTeam);
                global.slideModalShow('#teamRosterEdit', '.page-header');
            };


            //Get all data for this season team
            var getSeasonTeam = function () {
                API.get('/organization/GetSeasonTeamDetails/' + _seasonTeamId, { ShowLoader: true }).then(function (data) {

                    $scope._seasonTeam = data.OrgSeasonTeam;

                    $scope._coachListForPrint = data["OrgCoachConfigList"];
                    angular.copy(data["OrgCoachConfigList"], notifyCoachList);

                    $scope._teamCoaches = data["OrgCoachConfigList"];

                    if ($scope._seasonTeam.RosterPhoto != null && $scope._seasonTeam.RosterPhoto != '') {
                        $scope.teamLogo = $scope._seasonTeam.RosterPhoto + '?lastmodified=' + Date.now();
                    }
                    else {

                        $scope.teamLogo = dummyTeamLogoURL;
                    }

                    setTimeout(function () {
                        angular.forEach($scope._roster, function (obj, key) {
                            $('#player-' + obj.PlayerId).css("background-color", "#F2F2F2");
                        });
                    }, 2000);


                    if (isPrintPage) {
                        setTimeout(function () {
                            window.print();
                        }, 3000);
                    }

                });
            };

            var loadLookUpList = function (isInit) {
                API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=PLAYINGCATEGORY,ORGSPONSER', false)
                    .then(function (data) {
                        $scope._rosterLookup = data;

                        if (isInit) {
                            getSeasonTeam();
                        }
                    });
            };

            // Team logo
            $scope.img = '';
            $scope.croppedImage = '';
            $scope.uploadImage = function () {

                if ($scope.croppedImage.length > 500) {
                    $scope.teamLogo = $scope.croppedImage;
                }
            }

            $('#teamLogoModel').on('show.bs.modal', function () {
                $scope.img = '';
                $scope.croppedImage = '';
                $scope.$apply();
            });

            loadLookUpList(true);
           
            // window resize handler
            global.sliderResize();

            //Team Roster Uniform Report

            $scope.eventMetaId = 0;
            $scope.filterByUniform = [];
            var playerGridColumns = [];
            $scope._showllAllPlayerFlag = false;

            var initPlayerGridColumns = function () {
                playerGridColumns = [
                    { field: "PreferredJerseyNumber", title: "Jersey #", width: 80, id: "PreferredJerseyNumber" },
                    { field: "FullName", title: "Player", width: 150, id: "Player" },

                ];
                for (var i = 0; i < $scope.filterByUniform.length; i++) {
                    var uniformTypeName = $scope.filterByUniform[i].UniformName;
                    playerGridColumns.push({ field: uniformTypeName, title: uniformTypeName, width: 120, id: uniformTypeName })
                }
            }
            initPlayerGridColumns();

            var uniformRptPlayerGridOptionsInit = function () {
                $scope.uniformRptPlayerGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["seasonTeamUniformDetails"];
                                console.log("20");
                            },
                            total: function (data) {
                                return data["seasonTeamUniformDetails"] ? data["seasonTeamUniformDetails"].length : 0;
                            }
                        },
                        transport: {
                            read: function (e) {

                                API.get('/organization/GetOrgSeasonTeamUniform' + "?SeasonTeamId=" + _seasonTeamId, { ShowLoader: true }).then(function (data) {
                                    initPlayerGridColumns();
                                    data = data.Data;
                                    $scope.totalUniformTypes = data.totalUniform.TotalUniformTypes;

                                    if (data) {
                                        e.success(data);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "seasonTeamUniformDetails": [] });
                                    }

                                });
                            }
                        },
                        pageSize: 50,
                        serverPaging: false,
                        serverSorting: false
                    },
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 200, 500, 1000],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    scrollable: true,
                    sortable: true,
                    groupable: false,
                    pageSize: 20,
                    columns: playerGridColumns,
                    rowTemplate: function (dataItem) {

                        var template = "<tr>";

                        template += "<td>{{dataItem.PreferredJerseyNumber}} </td>";
                        template += "<td>{{dataItem.FullName}} </td>";

                        for (var i = 0; i < dataItem.UniformInfo.length; i++) {
                            var unSize = dataItem.UniformInfo[i].UniformSize;
                            template += "<td>"+ unSize +" </td>";
                        }

                        template += "</tr>";
                        return template;
                    }
                };
            }

            //Generate grid
            var generatePlayerGridColumns = function () {
                initPlayerGridColumns();
                for (var i = 0; i < $scope.filterByUniform.length; i++) {
                    title = $scope.filterByUniform[i].UniformName;
                }

                uniformRptPlayerGridOptionsInit();

                var gridHtml =
                    '<div class="table-responsive gridTable">' +
                    '<div class="maingrid" kendo-grid="uniformReportGrid" k-options="uniformRptPlayerGridOptions"></div>' +
                    '</div>';

                var elem = $("#uniformPlayerGridWrapper");
                elem.html('').append(gridHtml);
                $compile(elem.contents())($scope);
            };


            var getUniformType = function () {

                $scope.filterByUniform = [];
                $scope._lookupUniformType = [];

                API.get('/organization/GetOrgSeasonTeamUniform/' + "?SeasonTeamId=" + _seasonTeamId, { ShowLoader: true }).then(function (data) {

                    $scope.totalUniformTypes = data.Data.totalUniform.TotalUniformTypes;
                   
                    var uniformTypeArray = [];
                    uniformTypeArray = data.Data.uniformNameInfo;

                    if (uniformTypeArray.length) {
                        for (var i = 0; i < uniformTypeArray.length; i++) {
                            $scope._lookupUniformType.push(uniformTypeArray[i]);
                        }
                    }

                    $scope.filterByUniform = $scope._lookupUniformType;
                    generatePlayerGridColumns();

                });

            }; getUniformType();

        }]);

})(angular.module('AdminCoachModuleSPA'));