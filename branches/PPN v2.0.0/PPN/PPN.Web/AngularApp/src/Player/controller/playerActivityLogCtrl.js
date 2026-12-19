(function (module) {
    module.controller('playerActivityLogCtrl', ['$scope', 'API', '$http', '$timeout', '$filter', 'localStorageService', '$compile',
        function ($scope, API, $http, $timeout, $filter, localStorageService, $compile) {

            var _sportsID = 0;
            var _userId = 0;
            $scope._sportsName = '';
            if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
                _sportsID = localStorage['_SelectedSportsId'];
                $scope._sportsName = localStorage['_SelectedSportsName'];
            }

            if (localStorage['_UserId'] && localStorage['_UserId'] !== '0') {
                _userId = localStorage['_UserId'];
            }

            var _playerName = '';
            if (localStorage['_FirstName']) {
                _playerName = localStorage['_FirstName'] + " " + localStorage['_LastName'];
            }


            var monthArray = new Array();
            monthArray[0] = "January";
            monthArray[1] = "February";
            monthArray[2] = "March";
            monthArray[3] = "April";
            monthArray[4] = "May";
            monthArray[5] = "June";
            monthArray[6] = "July";
            monthArray[7] = "August";
            monthArray[8] = "September";
            monthArray[9] = "October";
            monthArray[10] = "November";
            monthArray[11] = "December";

            $scope.monthSelectorOptions = {
                start: "year",
                depth: "year"
            };

            $scope.getType = function (x) {
                return typeof x;
            };
            $scope.isDate = function (x) {
                return x instanceof Date;
            };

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

            $scope._totalDuration = 0;
            $scope._selectedFilter = 1;

            $scope._selectedOrg = 0;
            $scope.month = '';
            $scope.year = '';

            var date = new Date();
            $scope._startYear = 2016;
            $scope._endYear = (date.getFullYear() + 1); // current year +1
            $scope.month = (date.getMonth() + 1);
            $scope.year = date.getFullYear();

            $scope.dateMonthString = moment(new Date().toString()).format('MMMM YYYY');///-----

            $scope._startDate = '';
            $scope._endDate = '';
            $scope._currentSelectedOrg = {};
            var getActivityLogDataBeetWeenDate = function () {
                var getModel = {};
                getModel.FromDate = $scope._startDate;
                getModel.ToDate = $scope._endDate;
                getModel.UserId = _userId;
                getModel.SportsId = $scope._currentSelectedOrg.SportsId;
                getModel.OrganizationId = !$scope._selectedOrg ? 0 : $scope._selectedOrg;

                $scope._playerActivityLogData = [];
                if (_isParent)
                    getModel.UserId = _selectedChildUserId;

                API.getWithParams('/report/PlayerActivityLogReport', getModel, { ShowLoader: true }).then(function (data) {
                
                    var data = data.Data;
                    $scope._totalDuration = 0;
                    if (data && data.length) {
                        $scope._playerActivityLogData = addWeekAndDayNumber(data);
                    }

                    $timeout(function () {
                        var htmlTotalDuration = "";
                        //htmlTotalDuration += "<div><b> <sec-to-hr-min-sec seconds=";
                        //htmlTotalDuration += "'{{" + $scope._totalDuration + "}}'";
                        //htmlTotalDuration += "</sec-to-hr-min-sec></b></div>";

                        htmlTotalDuration += "<div><b>";
                        htmlTotalDuration += "{{" + $scope._totalDuration + '|formatHrsAndMinAndSec' + "}}";
                        htmlTotalDuration += "</b></div>";

                        $("#totalDurationAppend").html("").append(htmlTotalDuration);
                        $compile($("#totalDurationAppend").contents())($scope);

                    }, 500);

                }, function (e) {
                    console.log(e);
                });
            };

            $scope.setStartDateAndEndDate = function () {
                var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                $scope._startDate = $scope.month + '/' + 1 + '/' + $scope.year;
                $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
                getActivityLogDataBeetWeenDate();
            }; $scope.setStartDateAndEndDate();

            $scope.startChange = function () {


                if ($scope._selectedFilter == 3 || $scope._selectedFilter == '3') {

                    $scope._startDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    $scope._endDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    getActivityLogDataBeetWeenDate();

                }

                if ($scope._selectedFilter == 2 || $scope._selectedFilter == '2') {

                    var weekStart = moment($scope.dateString).startOf('week').toDate();
                    var weekEnd = moment(weekStart).add(6, 'day').toDate();

                    weekStartDate = moment(weekStart.toString()).format('MM/DD/YYYY');
                    weekEndDate = moment(weekEnd.toString()).format('MM/DD/YYYY');

                    $scope._startDate = weekStartDate;
                    $scope._endDate = weekEndDate;

                    getActivityLogDataBeetWeenDate();
                }

            };

            $scope.getChangedMonth = function (val) {

                var res = val.split(" ");

                var monthName = res[0];
                var year = res[1];

                var monthIndex = monthArray.indexOf(monthName);
                var month = (parseInt(monthIndex) + 1);

                var lastDay = new Date(parseInt(year), parseInt(month), 0);
                $scope._startDate = month + '/' + 1 + '/' + year;
                $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
                getActivityLogDataBeetWeenDate();
            };

            $scope._filterChange = function (val) {

                if (val == '1' || val == 1) {

                    var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                    $scope._startDate = $scope.month + '/' + 1 + '/' + $scope.year;
                    $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
                    getActivityLogDataBeetWeenDate();
                }

                if (val == '3' || val == 3) {

                    if (!$scope.dateString) {
                        $scope.dateString = moment(new Date().toString()).format('MM/DD/YYYY');
                    }
                    $scope._startDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    $scope._endDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    getActivityLogDataBeetWeenDate();
                }

                if (val == '2' || val == 2) {

                    if (!$scope.dateString) {
                        $scope.dateString = moment(new Date().toString()).format('MM/DD/YYYY');
                    }
                    var weekStart = moment($scope.dateString.toString()).startOf('week').toDate();
                    var weekEnd = moment(weekStart).add(6, 'day').toDate();

                    $scope._startDate = moment(weekStart.toString()).format('MM/DD/YYYY');;
                    $scope._endDate = moment(weekEnd.toString()).format('MM/DD/YYYY');;

                    getActivityLogDataBeetWeenDate();
                }

            }

            var GetOrgList = function () {
                var url = "/Profile/PlayerOrganizationsGet";
                if (_isParent)
                    url = "/Profile/PlayerOrganizationsGet?userId=" + _selectedChildUserId;
                API.get(url, { ShowLoader: true }).then(function (data) {
                    if (data && data['Data']) {
                        $scope.listOfOrg = data['Data'];
                        if (data['Data'].length) {
                            $scope._selectedOrg = $scope.listOfOrg[0].OrganizationId;
                            angular.copy($scope.listOfOrg[0], $scope._currentSelectedOrg)
                            getActivityLogDataBeetWeenDate();
                        }
                    }
                });
            }
            GetOrgList();

            $scope._orgChange = function (item) {
                $scope._currentSelectedOrg = angular.copy(global.getMatchedPropertyByProperty($scope.listOfOrg, 'OrganizationId', parseInt($scope._selectedOrg), null));
                getActivityLogDataBeetWeenDate();
            };

            var addWeekAndDayNumber = function (list) {


                for (var i = 0; i < list.length; i++) {
                    if (list[i].ActivityDuration) {
                        $scope._totalDuration += list[i].ActivityDuration
                    }

                    list[i].Week = getWeekNumber(list[i].EventStartDate);
                    list[i].Day = moment.utc(list[i].EventStartDate).format("MM/DD/YYYY");
                }

                return list;
            }
            var getWeekNumber = function (date) {
                var wn = 1;
                var day = parseInt(moment.utc(date).format("D"));
                if (day > 7 && day < 15) {
                    wn = 2;
                }
                else if (day > 14 && day < 22) {
                    wn = 3;
                }
                else if (day > 21 && day < 29) {
                    wn = 4;
                }
                else if (day > 28) {
                    wn = 5;
                }
                return wn;
            };

            $scope.duration_for = function (seconds) {
                if (!seconds) return
                var days = Math.floor(seconds / 86400);
                var hours = Math.floor((seconds % 86400) / 3600);
                var mins = Math.floor(((seconds % 86400) % 3600) / 60);
                var secs = ((seconds % 86400) % 3600) % 60;
                return (days > 0 ? days + ' d ' : '') + (hours > 0 ? hours + (hours == 1 ? ' hr ' : ' hrs ') : '') + (mins > 0 ? mins + (mins == 1 ? ' min ' : ' mins ') : '') + (secs > 0 ? secs + (secs == 1 ? ' sec ' : ' secs ') : '');

                //return (days > 0 ? days + 'd ' : '') + ('00' + hours).slice(-2) + ':' + ('00' + mins).slice(-2) + ':' + ('00' + secs).slice(-2);
            }

            $scope._printActivityLogData = function () {
                if (!$scope._selectedOrg) {
                    return;
                }
                var orgName = encodeURIComponent($scope._currentSelectedOrg.OrganizationName);

                var userIdToPass = _userId;
                if (_isParent)
                    userIdToPass = _selectedChildUserId;

                var isWeekLblDisplay = ($scope._selectedFilter == 2 || $scope._selectedFilter == 3) ? false : true;

                window.open(baseURL + '/user-p#/playerActivityLogPrint?userId=' + userIdToPass + '&playerName=' + _playerName + '&startDate=' + $scope._startDate + '&endDate=' + $scope._endDate + '&sportsId=' + $scope._currentSelectedOrg.SportsId + '&orgId=' + $scope._selectedOrg + '&orgName=' + orgName + '&orgImg=' + $scope._currentSelectedOrg.ProfilePhoto + '&weekDisplay=' + isWeekLblDisplay, '_blank');
            };

            global.sliderResize();
        }]);
})(angular.module('PlayerModuleSPA'));