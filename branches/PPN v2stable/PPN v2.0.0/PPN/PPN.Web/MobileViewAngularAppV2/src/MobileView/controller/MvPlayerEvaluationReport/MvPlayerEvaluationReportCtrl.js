(function (module) {

    function removeA(arr) {
        var what, a = arguments, L = a.length, ax;
        while (L > 1 && arr.length) {
            what = a[--L];
            while ((ax = arr.indexOf(what)) !== -1) {
                arr.splice(ax, 1);
            }
        }
        return arr;
    };

    module.controller('MvPlayerEvaluationReportCtrl', ['$scope', 'API', '$location', '$compile', '$filter', '$timeout',
        function ($scope, API, $location, $compile, $filter, $timeout) {
            $scope.goToNetiveApp = function () {
                //call function here netive ..
                var obj = {
                    FunctionName: "PlayerEvaluationReport",
                    EventMetaId: "",
                    EventTitle: "",
                    SurveyId: ""
                };
                PPN.exitWebView(JSON.stringify(obj));
            };

            $scope.userType = window.GlbUserType ? window.GlbUserType.toLowerCase() : "";
            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;
            $scope._sportsId = 0;



            if (window.SportsId && window.SportsId !== '0') {
                $scope._sportsId = window.SportsId;
            }

            if ($scope.userType == 'coach' || $scope.userType == 'Coach') {
                $scope.isCoach = true;
                if (GlbCoachRole && GlbCoachRole == 'Org_Admin') {
                    $scope.isCoachAdmin = true;
                }
                if (GlbCoachRole && GlbCoachRole == 'Org_Executive') {
                    $scope.isCoachExecutive = true;
                }
            }
            if ($scope.userType == 'player' || $scope.userType == 'Player') {
                $scope.isPlayer = true;
                //to test from web view web
                if (!window.SportsId)
                    window.SportsId = localStorage._SelectedSportsId;
            }
            $scope._userTimeZoneOffSet = GlbUserTimeZoneOffSet;
            var _orgId = 0;
            if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
                _orgId = window.GlbOrganizationId;
            } else {
                //for browser ..
                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    _orgId = localStorage['_OrgId'];
                }
            }

            $scope._orgName = '';
            $scope._orgLogo = '';
            $scope._seasonName = '';

            if (window.GlbOrganizationName) {
                $scope._orgName = window.GlbOrganizationName;
            } else {
                $scope._orgName = "";
            }

            if (window.GlbOrganizationLogo) {
                $scope._orgLogo = window.GlbOrganizationLogo;
            } else {
                if (localStorage._OrgLogo) {
                    $scope._orgLogo = apiBaseURL + localStorage._OrgLogo; //when open with browser
                } else {
                    $scope._orgLogo = '';
                }
            }

            if (window.GlbSeasonName) {
                $scope._seasonName = window.GlbSeasonName;
            } else {
                $scope._seasonName = window.GlbSeasonName;
            }
            //--------------------------------------------------------
            var _currentDate = new Date();
            $scope._pageNumber = 1;
            $scope._pageSize = 5;
            $scope._isInjuredOnly = true;

            //create start Date
            //var date = new Date();
            //var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();
            //var d = new Date(); // today!
            //var x = 30; // go back 30 days!
            //d.setDate(d.getDate() - x);
            //var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

            var date = new Date();
            var currentYear = date.getFullYear();
            var currentMonth = date.getMonth() + 1;
            $scope._selectedPlayer = {};

            $scope.selectedYearS = '';
            $scope.selectedMonthS = '';  //(date.getMonth() + 1);
            $scope.selectedMonthNumS = '';
            $scope.searchSDate = '';
            $scope.searchEDate = '';

            $scope._month = new Array();

            $scope._month[0] = "Jan";
            $scope._month[1] = "Feb";
            $scope._month[2] = "Mar";
            $scope._month[3] = "Apr";
            $scope._month[4] = "May";
            $scope._month[5] = "Jun";
            $scope._month[6] = "Jul";
            $scope._month[7] = "Aug";
            $scope._month[8] = "Sep";
            $scope._month[9] = "Oct";
            $scope._month[10] = "Nov";
            $scope._month[11] = "Dec";
            var startYear = 2017;
            $scope.listOfYear = [];
            var createYears = function () {
                for (var i = startYear; i <= currentYear; i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            }; createYears();
            $scope._availabilityReportUserListHistory = [];
            //Search startDate creation..
            $scope.selectedYearS = (currentYear > 2017) ? (currentYear - 1) : startYear;
            $scope.selectedMonthS = $scope._month[(date.getMonth() - 1)];  //set previous month default
            if (date.getMonth() == 0) {
                $scope.selectedMonthS = $scope._month[(11)];
            }

            $scope.selectedMonthNumS = (date.getMonth() + 1); // set default month number
            $scope.createSDate = function () {
                $scope.searchSDate = $scope.selectedMonthNumS + '/' + 1 + '/' + $scope.selectedYearS;
            };

            $scope.getSelectedItemMonthS = function (sm) {
                var index = $scope._month.indexOf(sm);
                $scope.selectedMonthS = sm;
                $scope.selectedMonthNumS = index + 1;
                $scope.createSDate();
            };

            $scope.getSelectedItemYearS = function (year) {
                $scope.selectedYearS = year;
                $scope.createSDate();
            };
            $scope.createSDate();
            //End search startDate creation..

            //Search EndDate creation..
            $scope.selectedYearE = currentYear;
            $scope.selectedMonthE = $scope._month[date.getMonth()];
            $scope.selectedMonthNumE = currentMonth;
            $scope.createEDate = function () {
                var lastDay = new Date(parseInt($scope.selectedYearE), parseInt($scope.selectedMonthNumE), 0);
                $scope.searchEDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            };
            $scope.getSelectedItemMonthE = function (monthName) {
                var index = $scope._month.indexOf(monthName);
                $scope.selectedMonthE = monthName;
                $scope.selectedMonthNumE = index + 1;
                $scope.createEDate();
            };
            $scope.getSelectedItemYearE = function (year) {
                $scope.selectedYearE = year;
                $scope.createEDate();
            };
            $scope.createEDate();
            //Search EndDate creation...

            //***********Player List Report Section*********************//

            $scope.eventMetaId = 0;
            var fcll = 0;
            $scope._lookupActivity = [];
            $scope.filterByActivities = [];
            var playerGridColumns = [];
            var filteredActivityIds = [];
            $scope._showllAllPlayerFlag = false;

            $scope.startDateOnPlayer = "";
            $scope.eventLocation = "";

            $scope.FilterModel = {};
            $scope._listplayerEvents = [];
            var filterOptions = {};

            $scope._listOfPlayersData = [];

            var pageNumber = 1;
            var pageSize = 20;

            var playerPageNo = 1;
            var playerPageSize = 20;

            var playerModel = {};
            $scope.listOfPlayerModel = {};

            $scope._isShowNoteSection = false;

            var modelEvent = {};
            $scope._listplayerEvents = [];
            function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
            function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
            function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };
            $scope._currentLogDates = [];

            var getPlayerEventList = function () {
                var dir = "asc";
                var field = "EventTitle";
                filterOptions = {};
                $scope.FilterModel.StartDate = $scope.searchSDate;
                $scope.FilterModel.EndDate = $scope.searchEDate;
                filterOptions = {
                    SportsId: window.SportsId,
                    PageNumber: pageNumber,
                    PageSize: pageSize,
                    Dir: dir,
                    Field: field,
                    SearchText: $scope.FilterModel.SearchText,
                    StartDate: $scope.FilterModel.StartDate,
                    EndDate: $scope.FilterModel.EndDate,
                    TimeZoneIdentifier: $scope._userTimeZoneOffSet
                };


                API.getWithParams('/Scheduler/GetPlayerEvaluationList', filterOptions, { ShowLoader: true }).then(function (data) {
                    if (data && data.Data) {
                        modelEvent = data;
                    }
                    console.log(data);

                    if (data && data.Data && data.Data.PlayerLatestEvaluationModel) {
                        angular.forEach(data.Data.PlayerLatestEvaluationModel, function (item, key) {

                            item.StartDate = $filter('date')(item.StartDate, "MM/dd/yyyy");
                            $scope._listplayerEvents.push(item);


                            $scope._newActivityList = [];
                            angular.copy($scope._listplayerEvents, $scope._newActivityList);

                            $scope._logDates = [];
                            for (var i = 0; i < $scope._newActivityList.length; i++) {
                                $scope._newActivityList[i].StartDate = moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY");
                                if ($scope._logDates.indexOf(moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY")) < 0) {
                                    var formatedDate = moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY");

                                    $scope._logDates.push(formatedDate);
                                }
                                $scope._newActivityList[i].StartDate = moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY");
                            };

                            var listOfFromattedLogDate = [];
                            for (var i = 0; i < $scope._logDates.length; i++) {
                                var arrayDate = $scope._logDates[i].split('/');
                                var dateStr = arrayDate[1] + "-" + arrayDate[0] + "-" + arrayDate[2]; //DD-MM-YYYY
                                listOfFromattedLogDate.push(dateStr);
                            };

                            listOfFromattedLogDate.sort(dmyOrdD);

                            var finalList = [];
                            for (var i = 0; i < listOfFromattedLogDate.length; i++) {
                                var arrayDate = listOfFromattedLogDate[i].split('-');
                                var strDate = arrayDate[1] + '/' + arrayDate[0] + '/' + arrayDate[2]; //MM/DD/YYYY
                                finalList.push(strDate);
                            };
                            $scope._logDates = [];
                            $scope._logDates = finalList;
                        });
                    }
                }, function (err) {
                    console.log(data);
                });
            };
            getPlayerEventList();

            $scope.getDataByDate = function (date) {
                try {
                    return global.getMatchedListByProperty($scope._newActivityList, 'StartDate', date);
                } catch (e) {
                    return [];
                }
            }

            $scope.showMore = function () {

                pageNumber++;
                if (pageNumber <= modelEvent.Data.Pagination.TotalPages) {
                    getPlayerEventList();
                }
            };

            $scope.getPlayerEventsData = function () {
                $scope._listplayerEvents = [];
                pageNumber = 1;
                pageSize = 20;
                getPlayerEventList();
            };

            var currentPlayerInfo = {};
            $scope.EventMetaId = '';
            $scope.EventTitle = "";
            $scope.playerInfoWithADModel = {};

            $scope.organizationName = "";
            $scope.organizationLogo = "";

            $scope.defaultImg = baseURL + '/Content/images/dummy-profile-img.png';


			$scope.getEvalReportByPlayer = function (evt) {
                if (!evt || !evt.TryoutId || !evt.EventMetaId) {
                    return;
                }



                $scope.UserId = 0;
                $scope.TryoutId = evt.TryoutId;
                $scope.EventMetaId = evt.EventMetaId;
                $scope.EventTitle = evt.EventTitle;
                $scope.StartDate = evt.StartDate;
                $scope.EndDate = evt.EndDate;
				$scope.OrgName = evt.OrgName;
				$scope.OrganizationId = evt.OrganizationId;

                getPlayerDetailsWithActivites($scope.UserId);
                getProgramReportOfPlayer($scope.EventMetaId, $scope.UserId);
				getPbTemplateCoachSummary($scope.TryoutId);
				notesDetails($scope.OrganizationId);
			}

			$scope.organizatoinRatingList = [];

			var notesDetails = function (orgId) {
				//API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + orgId).then(function (data) {
				//	$scope.organizatoinRatingList = [];
				//	if (data && data.ScoreColorList.length > 0) {
    //                    $scope.organizatoinRatingList = data.ScoreColorList;



				//	}
				//});
			};


            var getPlayerDetailsWithActivites = function (playerId) {

                API.get('/orgplayer/PlayerDetailsofTryout/' + $scope.EventMetaId + '/' + playerId, { ShowLoader: true }).then(function (data) {
                   
                    $scope.playerInfoWithADModel = data.Data;

                    angular.forEach($scope.playerInfoWithADModel.ActivityMeasurements, function (item, key) {

                        if (item && item.MeasuredValueList && item.MeasuredValueList.MeasuredValue.length) {
                            removeA(item.MeasuredValueList.MeasuredValue, 'N/A');
                            removeA(item.MeasuredValueList.MeasuredValue2, 'N/A');
                            removeA(item.MeasuredValueList.MeasuredValue3, 'N/A');
                        }
                        if (item && item.MeasuredValueList && item.MeasuredValueList.EvaluationPoint.length) {
                            item.MeasuredValueList.EvaluationPoint = item.MeasuredValueList.EvaluationPoint.filter(function (returnableObjects) {
                                return returnableObjects.Code != 'NULL';
                            });
                        }
                    })

                    $scope.organizationName = data.Data.OrganizationName;
                    $scope.organizationLogo = data.Data.OrganizationLogo ? data.Data.OrganizationLogo : baseURL + "/Content/images/logo.png";
                    initSlider.callSlider('#playerEvaluationListSlider');
                });
            };

            //Program report of player
            $scope._programReportOfPlayer = {};
            var getProgramReportOfPlayer = function (eventMetaId, userId) {
                var input = {
                    EventMetaId: eventMetaId,
                    UserId: userId
                };
                $scope._programReportOfPlayer = {};
                API.getWithParams("/report/ActivityPerformanceReportGet", input).then(function (data) {
                    console.log('check');
                    console.log(data);
                    $scope._programReportOfPlayer = data.Data;
                    //renderChart();
                });
            }

            //PbTemplate coach summary
            var initPbTemplateSummary = function () {
                $scope.pbTemplateSummary = {
                    Strength: "",
                    Weakness: "",
                    ActionPlan: "",
                    CoachNotes: ""
                };
            }
            initPbTemplateSummary();

            var getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateSummary.Strength = data.Data.Strength;
                        $scope.pbTemplateSummary.Weakness = data.Data.Weakness;
                        $scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
                    }
                });
            }
            $scope.organizatoinRatingList = [];

            var notesDetails = function () {
                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + $scope.OrganizationId).then(function (data) {
                    $scope.organizatoinRatingList = [];
                    if (data && data.ScoreColorList.length > 0) {
                        $scope.organizatoinRatingList = data.ScoreColorList;



                        console.log(JSON.stringify($scope.organizatoinRatingList));

                        angular.forEach($scope.organizatoinRatingList, function (item, key) {

                            if (item.EvaluationDescription) {
                                $scope._isShowNoteSection = true;
                                // console('success');
                            }
                        });
                    }
                });
            };
            $timeout(function () {
                notesDetails();
            }, 500);

            // Windows Size detection
            $scope.windowSize = $(window).width();
            $(window).resize(function () {
                $scope.$apply(function () {
                    $scope.windowSize = $(window).width();
                });

            });

        }]);

})(angular.module('MobileViewModule'));