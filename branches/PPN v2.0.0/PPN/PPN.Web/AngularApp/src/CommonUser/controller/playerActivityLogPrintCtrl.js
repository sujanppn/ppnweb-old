(function (module) {

    module.controller('playerActivityLogPrintCtrl', ['$scope', 'API', 'dialogService', 'inform', 'blockUI', '$http', '$timeout', '$location', '$compile',
        function ($scope, API, dialogService, inform, blockUI, $http, $timeout, $location, $compile) {

            $('.ppn-float-notification').hide();
            var path;

            var _orgId = 0;
            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }
            $scope._orgLogo = '';
            $scope.isCoach = false;
            if (localStorage._UserType == 'Coach') {
                $scope.isCoach = true;
                $scope._orgLogo = apiBaseURL + localStorage._OrgLogo;
            }

            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
            $scope.userId = 0;
            $scope._organizationName = '';

            $scope._startDate = '';
            $scope._endDate = '';

            $scope.startDateCalendar = '';

            $scope._userId = 0;
            $scope._organizationId = 0;
            $scope._sportsId = 0;
            $scope._playerName = '';
            $scope._orgName = '';

            $scope._isWeekShow = false;

            $scope.isFitInOnePage = true;
            $scope._totalDuration = 0;


            var _getActivityLogFromPlayer = function (userId) {
                if (userId && userId != '0') {
                    var getModel = {};
                    getModel.FromDate = $scope._startDate;
                    getModel.ToDate = $scope._endDate;
                    getModel.UserId = userId;
                    getModel.OrganizationId = $scope._organizationId;
                    getModel.SportsId = $scope._sportsId;

                    $scope._playerActivityLogData = [];

                    API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {
                        var data = data.Data;
                        if (data && data.length) {
                            $scope._playerActivityLogData = addWeekAndDayNumber(data);


                            $timeout(function () {

                                var htmlTotalDuration = "";
                                htmlTotalDuration += "<div><b>";
                                htmlTotalDuration += "{{" + $scope._totalDuration + '|formatHrsAndMinAndSec' + "}}";
                                htmlTotalDuration += "</b></div>";

                                $("#totalDurationAppendPrint").html("").append(htmlTotalDuration);
                                $compile($("#totalDurationAppendPrint").contents())($scope);

                            }, 500);


                        }


                    });
                }
            };

            var getActivityLogDataBeetWeenDate = function (playerId) {
                if (playerId && playerId != '0') {
                    var getModel = {};
                    getModel.FromDate = $scope._startDate;
                    getModel.ToDate = $scope._endDate;
                    getModel.PlayerId = playerId;
                    $scope._playerActivityLogData = [];
                    API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {
                        var data = data.Data;
                        if (data && data.length) {
                            $scope._playerActivityLogData = addWeekAndDayNumber(data);

                            $timeout(function () {

                                var htmlTotalDuration = "";
                                htmlTotalDuration += "<div><b>";
                                htmlTotalDuration += "{{" + $scope._totalDuration + '|formatHrsAndMinAndSec' + "}}";
                                htmlTotalDuration += "</b></div>";

                                $("#totalDurationAppendPrint").html("").append(htmlTotalDuration);
                                $compile($("#totalDurationAppendPrint").contents())($scope);

                            }, 500);

                        }

                    });
                }
            };

            path = $location.search();

            if (path) {

                if ($scope.isCoach) {

                    $scope._startDate = path.startDate;
                    var datesArray = $scope._startDate.split('/');
                    $scope.startDateCalendar = new Date(datesArray[2], (parseInt(datesArray[0]) - 1), datesArray[1]);
                    $scope._endDate = path.endDate;
                    $scope._playerId = path.playerId;
                    $scope._playerName = path.playerName;
                    getActivityLogDataBeetWeenDate($scope._playerId);

                } else {

                    $scope._startDate = path.startDate;
                    var datesArray = $scope._startDate.split('/');
                    $scope.startDateCalendar = new Date(datesArray[2], (parseInt(datesArray[0]) - 1), datesArray[1]);
                    $scope._endDate = path.endDate;
                    $scope._userId = path.userId;
                    $scope._organizationId = path.orgId;
                    $scope._sportsId = path.sportsId;
                    $scope._playerName = path.playerName;
                    $scope._organizationName = path.orgName;
                    $scope._orgLogo = path.orgImg;
                    _getActivityLogFromPlayer($scope._userId);

                }

                if (path.weekDisplay == "true") {
                    $scope._isWeekShow = true;
                } else {
                    $scope._isWeekShow = false;
                }

            }



            $scope._playerActivityLogData = [];
            var addWeekAndDayNumber = function (list) {
                for (var i = 0; i < list.length; i++) {
                    if (list[i].ActivityDuration) {
                        $scope._totalDuration += list[i].ActivityDuration;
                    }
                    list[i].Week = getWeekNumber(list[i].EventStartDate);
                    list[i].Day = moment.utc(list[i].EventStartDate).format("MM/DD/YYYY");
                }
                return list;
            };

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

            if ($scope.isCoach) {
                var roleList = JSON.parse(localStorage._Roles).ROLELIST;
                var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));
                $scope._organizationName = currentOrg.OrganizationName;
            }


            $scope.printThisPage = function () {
                setTimeout(function () {
                    window.print();
                }, 1000);
            }

            $timeout(function () {
                $('.k-footer').hide();
                $('.k-link.k-nav-prev').hide();
                $('.k-link.k-nav-next').hide();
            })
            global.sliderResize();
        }]);

})(angular.module('PlayerActivityPrintModule', []));