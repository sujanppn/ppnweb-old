(function (module) {
    module.controller('MvInjuryReportCtrl', ['$scope', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService',
        function ($scope, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService) {

            $scope.userType = window.GlbUserType ? window.GlbUserType.toLowerCase() : "";
            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;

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
            $scope.selectedYearS = (startYear > 2017) ? (currentYear - 1) : startYear;
            $scope.selectedMonthS = $scope._month[0];
            $scope.selectedMonthNumS = 1;
            $scope.createSDate = function () {
                $scope.searchSDate = $scope.selectedMonthNumS + '/' + 1 + '/' + $scope.selectedYearS;
            };

            //$scope.getSelectedItemMonthS = function (index, monthName) {
            //    alert(index + "," + monthName);
            //    $scope.selectedMonthS = monthName;
            //    $scope.selectedMonthNumS = index + 1;
            //    $scope.createSDate();
            //};

            $scope.getSelectedItemMonthS = function (sm) {
                //console.log(sm);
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

            $scope._availabilityReportList = [];
            $scope._availabilityReportListHistory = [];

            var _getTodayInjuryList = function () {
                var filterOptions = {
                    OrganizationId: _orgId,
                    PageNumber: $scope._pageNumber,
                    PageSize: $scope._pageSize,
                    FromDate: _currentDate,
                    ToDate: '',
                    IsInjuredOnly: $scope._isInjuredOnly,
                    UserTimezone: $scope._userTimeZoneOffSet,
                    ShowAll: 1
                };
                API.getWithParams('/report/AvailabilityReportGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    if (data && data.Data.AvailabilityReport) {
                        angular.copy(data.Data.AvailabilityReport, $scope._availabilityReportList);
                    }
                }, function (err) {
                });
            }; _getTodayInjuryList();

            $scope.getPastInjuryData = function () {
                var filterOptions = {
                    OrganizationId: _orgId,
                    PageNumber: $scope._pageNumber,
                    PageSize: $scope._pageSize,
                    FromDate: $scope.searchSDate,
                    ToDate: $scope.searchEDate,
                    IsInjuredOnly: $scope._isInjuredOnly,
                    UserTimezone: $scope._userTimeZoneOffSet,
                    ShowAll: 1
                };
                API.getWithParams('/report/AvailabilityReportGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    $scope._availabilityReportListHistory = [];
                    if (data && data.Data.AvailabilityReport) {
                        angular.copy(data.Data.AvailabilityReport, $scope._availabilityReportListHistory);
                    }
                }, function (err) {
                });
            }; 

            $scope.getHistoryData = function () {

                $scope.selectedYearS = (startYear > 2017) ? (currentYear - 1) : startYear;
                $scope.selectedMonthS = $scope._month[0];
                $scope.selectedMonthNumS = 1;
                $scope.createSDate();

                $scope.selectedYearE = currentYear;
                $scope.selectedMonthE = $scope._month[date.getMonth()];
                $scope.selectedMonthNumE = currentMonth;
                $scope.createEDate();

                $scope.getPastInjuryData();

            };
            $scope._openDetailInjuryReport = function (item) {

                $scope._selectedPlayer = {};
                angular.copy(item, $scope._selectedPlayer);

                //var srchYear = startYear > 2017 ? (currentYear - 1) : startYear;
                var srchYear = startYear;
                var fromDate = 01 + '/' + 01 + '/' + srchYear;
                var lastDay = new Date(parseInt(currentYear), parseInt(currentMonth), 0);
                var toDate = moment(lastDay.toString()).format('MM/DD/YYYY');

                //var filterOptions = {
                //    OrganizationId: _orgId,
                //    UserId: item.UserId,
                //    PageNumber: $scope._pageNumber,
                //    PageSize: $scope._pageSize,
                //    FromDate: $scope.searchSDate,
                //    ToDate: $scope.searchEDate,
                //    IsInjuredOnly: $scope._isInjuredOnly,
                //    UserTimezone: $scope._userTimeZoneOffSet,
                //    ShowAll: 1
                //};
                //API.getWithParams('/report/UserInjuredHistoryGet', filterOptions, true).then(function (data) {
                //    $scope._availabilityReportUserListHistory = [];
                //    if (data && data.Data.AvailabilityReport) {
                //        angular.copy(data.Data.AvailabilityReport, $scope._availabilityReportUserListHistory);
                //    }
                //    initSlider.callSlider('#surveyPlayerInjuryReport');
                //}, function (err) {
                //});

                userPastList();

            };


            var userPastList = function () {
                var filterOptions = {
                    OrganizationId: _orgId,
                    UserId: $scope._selectedPlayer.UserId,
                    PageNumber: $scope._pageNumber,
                    PageSize: $scope._pageSize,
                    FromDate: $scope.searchSDate,
                    ToDate: moment(new Date().toString()).format('MM/DD/YYYY'),
                    IsInjuredOnly: $scope._isInjuredOnly,
                    UserTimezone: $scope._userTimeZoneOffSet,
                    ShowAll: 1
                };
                API.getWithParams('/report/UserInjuredHistoryGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    $scope._availabilityReportUserListHistory = [];
                    if (data && data.Data) {
                        angular.copy(data.Data, $scope._availabilityReportUserListHistory);
                    }
                    initSlider.callSlider('#surveyPlayerInjuryReport');
                }, function (err) {
                });
            };

            $scope.userPastList = function () {
                userPastList();
            };

            $scope.viewNotes = function (noteView) {
                $scope.note = noteView;

            };

            $scope.goToNetiveApp = function () {
                //call function here netive ..
                try {
                    PPN.exitReportDetail();
                } catch (e) {
                }
                try {
                    var obj = {
                        FunctionName: "exitInjuryReport",
                        EventMetaId: "",
                        EventTitle: "",
                        SurveyId: ""
                    };
                    PPN.exitWebView(JSON.stringify(obj));
                } catch (e) {

                }

            };
        }]);

})(angular.module('MobileViewModule'));