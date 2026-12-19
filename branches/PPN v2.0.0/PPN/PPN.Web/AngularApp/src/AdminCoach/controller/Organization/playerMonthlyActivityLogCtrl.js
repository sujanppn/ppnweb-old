(function (module) {
    module.controller('playerMonthlyActivityLogCtrl', ['$scope', 'API', 'dialogService', 'inform', 'blockUI', '$http', '$timeout', '$compile',
        function ($scope, API, dialogService, inform, blockUI, $http, $timeout, $compile) {

            window.document.title = "Activity Log";

            var _orgId = 0;
            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }
            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";

            var date = new Date();
            $scope.listOfYear = [];
            var currentYear = date.getFullYear();
            var currentMonth = date.getMonth() + 1;
            var createYears = function () {
                var startYear = 2016;
                for (var i = startYear; i <= (currentYear + 1); i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            }; createYears();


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
            $scope._totalDuration = 0;
            $scope._selectedFilter = 1;
            $scope.dateMonthString = moment(new Date().toString()).format('MMMM YYYY');///-----
            $scope.dateString = "";

            $scope.month = '';
            $scope.year = '';
            $scope.month = currentMonth;
            $scope.year = currentYear;
            $scope._startDate = '';
            $scope._endDate = '';
            $scope.viewAddUpdateModel = {};
            var initViewAddUpdateModel = function () {
                $scope.viewAddUpdateModel = {
                    Id: '',
                    OrgId: _orgId,
                    Description: '',
                    MeasurementRep: '',
                    PBActivityId: 0,
                    MeasuredValue1: '',
                    MeasuredValue2: '',
                    MeasuredValue3: '',
                    Date: moment(new Date()).format("MM/DD/YYYY")
                };
            };

            $scope.pBActivityList = [];
            $scope.currentActivity = {};
            $scope.playerSearch = function () {
                $scope.PageNumber = 1;

                $scope.getPlayerList($scope.PlayerName, $scope.PageNumber);
            };

            $scope.setStartDateAndEndDate = function () {
                var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                $scope._startDate = $scope.month + '/' + 1 + '/' + $scope.year;
                $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');

                if ($scope._currentPlayerInfo && $scope._currentPlayerInfo.PlayerId > 0) {
                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                }
            };
            $scope.setStartDateAndEndDate();



            $scope.startChange = function () {

                if ($scope._selectedFilter == 3 || $scope._selectedFilter == '3') {

                    $scope._startDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    $scope._endDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                }

                if ($scope._selectedFilter == 2 || $scope._selectedFilter == '2') {

                    var weekStart = moment($scope.dateString).startOf('week').toDate();
                    var weekEnd = moment(weekStart).add(6, 'day').toDate();

                    weekStartDate = moment(weekStart.toString()).format('MM/DD/YYYY');
                    weekEndDate = moment(weekEnd.toString()).format('MM/DD/YYYY');

                    $scope._startDate = weekStartDate;
                    $scope._endDate = weekEndDate;

                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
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
                $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
            };
            $scope._filterChange = function (val) {

                if (val == '1' || val == 1) {
                    var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                    $scope._startDate = $scope.month + '/' + 1 + '/' + $scope.year;
                    $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                }

                if (val == '3' || val == 3) {

                    if (!$scope.dateString) {
                        $scope.dateString = moment(new Date().toString()).format('MM/DD/YYYY');
                    }
                    $scope._startDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    $scope._endDate = moment($scope.dateString.toString()).format('MM/DD/YYYY');
                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                }

                if (val === '2' || val === 2) {

                    if (!$scope.dateString) {
                        $scope.dateString = moment(new Date().toString()).format('MM/DD/YYYY');
                    }
                    var weekStart = moment($scope.dateString.toString()).startOf('week').toDate();
                    var weekEnd = moment(weekStart).add(6, 'day').toDate();

                    $scope._startDate = moment(weekStart.toString()).format('MM/DD/YYYY');;
                    $scope._endDate = moment(weekEnd.toString()).format('MM/DD/YYYY');;

                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                }

            };

            $scope._playerActivityLogData = [];
            $scope.PageNumber = 1;
            $scope.PlayerName = '';
            $scope.TotalPages = '';
            $scope.hideNext = false;

            $scope._currentPlayerInfo = {};

            $scope.getPlayerList = function (playerName, pageNumber) {
                var filterOptions = {
                    OrgId: _orgId,
                    ShowAll: 1,
                    PageNumber: pageNumber,
                    PageSize: 10,
                    Dir: "",
                    Field: "PlayerName",
                    UserStatuses: "activeUserstatus,inactiveUserstatus",
                    PlayerName: playerName ? playerName : '',
                    NonSeasonPlayerOnly: false,
                    IsOrgMemberOnly: false
                };
                API.getWithParams('/orgplayer/Get', filterOptions).then(function (data) {
                    if (data.Data && data.Data.Players && data.Data.Players.length) {
                        angular.forEach(data.Data.Players, function (item, key) {
                            if (item.UserProfileImage != null && item.UserProfileImage != '' && typeof item.UserProfileImage != 'undefined') {
                                item.UserProfileImage = item.UserProfileImage + '?d=' + (new Date()).getMilliseconds();
                            }
                        });
                        $scope.orgPlayerList = data.Data.Players;
                        $scope.pagination = data.Data.Pagination;
                        $scope.TotalPages = $scope.pagination.TotalPages;
                        $scope._currentPlayerInfo = $scope.orgPlayerList[0];
                        $scope.getActivityLogDataBeetWeenDate($scope.orgPlayerList[0].PlayerId);
                    }
                    else {
                        console.log('data not available');
                    }

                    setTimeout(function () {
                        var reqHeightForWhiteTile = $(window).height() - 230;
                        $('.white-tile-group').height(reqHeightForWhiteTile);
                        //$('.white-tile--height-fix').css({ 'min-height': reqHeightForWhiteTile });
                        $('.white-tile--height-fix').css({ 'height': reqHeightForWhiteTile });
                    }, 1000);

                }, function (err) {
                    console.log(err);
                });
            }
            $scope.getPlayerList($scope.PlayerName, $scope.PageNumber);

            $scope.next = function () {
                $scope.PageNumber += 1;
                if ($scope.PageNumber < $scope.pagination.TotalPages) {
                    $scope.getPlayerList($scope.PlayerName, $scope.PageNumber);
                    $scope.hideNext = false;
                } else if ($scope.PageNumber = $scope.pagination.TotalPages) {
                    $scope.getPlayerList($scope.PlayerName, $scope.PageNumber);
                    $scope.hideNext = true;
                } else {
                    //
                }
            }
            $scope.prev = function () {
                if ($scope.PageNumber > 1) {
                    $scope.PageNumber -= 1;
                    $scope.getPlayerList($scope.PlayerName, $scope.PageNumber);
                    $scope.hideNext = false;
                }

            }

            var addWeekAndDayNumber = function (list) {
                for (var i = 0; i < list.length; i++) {
                    if (list[i].ActivityDuration) {
                        $scope._totalDuration += list[i].ActivityDuration;
                    }
                    list[i].Week = getWeekNumber(list[i].EventStartDate);
                    list[i].Day = moment.utc(list[i].EventStartDate).format("MM/DD/YYYY");
                }
                return list;
            }
            // End of user doc
            $scope.getActivityLogDataBeetWeenDate = function (playerId) {
                var getModel = {};
                getModel.FromDate = $scope._startDate;
                getModel.ToDate = $scope._endDate;
                getModel.PlayerId = playerId;
                $scope._playerActivityLogData = [];
                API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {

                    var data = data.Data;
                    $scope._totalDuration = 0;
                    if (data && data.length) {
                        $scope._playerActivityLogData = addWeekAndDayNumber(data);
                    }
                    $timeout(function () {

                        var htmlTotalDuration = "";
                        htmlTotalDuration += "<div><b>";
                        htmlTotalDuration += "{{" + $scope._totalDuration + '|formatHrsAndMinAndSec' + "}}";
                        htmlTotalDuration += "</b></div>";

                        $("#totalDurationAppend").html("").append(htmlTotalDuration);
                        $compile($("#totalDurationAppend").contents())($scope);

                    }, 500);
                });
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


            $scope._deletActivityLogEntryes = function (item) {

                if (confirm('Are you sure want to delete?')) {

                    if (item.EventMetaId && item.EventMetaId > 0 && item.EventMetaId !== '0') {

                        var pbtActivityId = item.PBTemplateActivityId;
                        var tryoutID = item.TryoutId;
                        var activitySetId = item.PlayerActivitySetId;
                        var useSet = false;

                        if (item.PlayerActivitySetId && item.PlayerActivitySetId > 0 && item.PlayerActivitySetId != '0') {
                            useSet = true;
                        }

                        var deleteUrl = '/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + tryoutID + '/' + pbtActivityId;

                        if (useSet) {
                            deleteUrl = '/Scheduler/PlayerActivityMeasurementDelete/' + tryoutID + '/' + pbtActivityId + '/' + activitySetId;
                        }

                        API.delete(deleteUrl, { ShowLoader: true }).then(function (data) {
                            //refresh log
                            $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                        });

                    } else {

                        url = '/activitybuilder/PlayerDailyActivityLogDelete/' + item.PlayerDailyActivityLogId + '/' + $scope._currentPlayerInfo.UserId + '/' + _orgId;
                        API.delete(url).then(function (data) {
                            $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                        });
                    }

                }
            };

            $scope._getCurrentPlayerData = function (currentPlayer, trgt) {
                $scope._currentPlayerInfo = {};
                $scope._currentPlayerInfo = currentPlayer;
                //console.log(currentPlayer);
                $scope.getActivityLogDataBeetWeenDate(currentPlayer.PlayerId);
                $('.white-tile-group >.white-tile').removeClass('activeTile');
                $(trgt.currentTarget).addClass('activeTile');
                var scrollPos = $('#activityLogPlayerName').offset().top;
                $(window).scrollTop(scrollPos - 200);
            };

            $scope._printActivityLogData = function () {
                var isWeekLblDisplay = ($scope._selectedFilter == 2 || $scope._selectedFilter == 3) ? false : true;
                window.open(baseURL + '/admin-c#/playerActivityLogPrint?playerId=' + $scope._currentPlayerInfo.PlayerId + '&playerName=' + $scope._currentPlayerInfo.PlayerName + '&startDate=' + $scope._startDate + '&endDate=' + $scope._endDate + '&weekDisplay=' + isWeekLblDisplay, '_blank');
            };

            $scope.orgactivity_kOptions = {
                filter: "contains",
                dataTextField: "ActivityName",
                dataValueField: "PBActivityId",
                dataSource: {
                    transport: {
                        read: function (e) {
                            e.success($scope.pBActivityList);
                        }
                    },
                    sort: { field: "ActivityName", dir: "asc" }
                },
                change: function (e) {

                }
            };
            var setCurrentPBActivity = function (pBActivityId) {
                if (!pBActivityId)
                    $scope.currentActivity = '';
                $scope.currentActivity = $scope.pBActivityList.filter(function (item) {
                    return item.PBActivityId == pBActivityId;
                })[0];
            };

            $scope._currentPBActivityChange = function (pBActivityId) {
                setCurrentPBActivity(pBActivityId);
                $scope.viewAddUpdateModel.MeasuredValue1 = '';
                $scope.viewAddUpdateModel.MeasuredValue2 = '';
                $scope.viewAddUpdateModel.MeasuredValue3 = '';
            };

            function getPBActivityList() {
                $scope.pBActivityList = [];
                var url = "/activitybuilder/PlayerActivityLogAllowedGet/" + _orgId;
                API.get(url, { ShowLoader: true }).then(function (data) {
                    data = data.Data;
                    if (data) {
                        $scope.pBActivityList = data;
                        //for dropdown in kendo
                        setTimeout(function () {
                            $("#pBActivityIdDDL").data("kendoDropDownList").dataSource.read();
                        });
                    }
                });
            } getPBActivityList();


            $scope._openAddUpdateSlider = function () {
                initViewAddUpdateModel();
                $scope.viewAddUpdateModel.OrgId = _orgId;
                //  getPBActivityList();
                global.slideModalShow('#LogEntryAddUpdateSlider', '.page-header', 'S');
            };

            $scope.LogEntryAddUpdateSliderCloseBtn = function () {
                //if ($scope.viewModel.SelectedOrgId != $scope.viewAddUpdateModel.OrgId) {
                //    $scope.viewAddUpdateModel.OrgId = $scope.viewModel.SelectedOrgId;
                //    getPBActivityList();
                //}
                global.slideModalShow('#LogEntryAddUpdateSlider', '.page-header', 'S');
            };

            $scope.addUpdateActivityLogEntry = function () {

                var model = {
                    Id: $scope.viewAddUpdateModel.Id,
                    OrgId: _orgId,
                    Date: $scope.viewAddUpdateModel.Date,
                    Description: $scope.viewAddUpdateModel.Description,
                    MeasurementRep: $scope.viewAddUpdateModel.MeasurementRep,
                    UserId: $scope._currentPlayerInfo.UserId,
                    PBActivityId: $scope.viewAddUpdateModel.PBActivityId,
                    MeasuredValue1: $scope.viewAddUpdateModel.MeasuredValue1,
                    MeasuredValue2: $scope.viewAddUpdateModel.MeasuredValue2,
                    MeasuredValue3: $scope.viewAddUpdateModel.MeasuredValue3
                    //OrganizationName: $scope.viewAddUpdateModel.OrganizationName
                };

                if ($scope.viewAddUpdateModel.PBActivityId) {
                    if ($scope.currentActivity.MeasurementUnitShortName1 === 'Yes/No') {
                        model.MeasuredValue1 = $scope.viewAddUpdateModel.MeasuredValue1 === true ? 1 : 0;
                    }
                    if ($scope.currentActivity.MeasurementUnitShortName2 === 'Yes/No') {
                        model.MeasuredValue2 = $scope.viewAddUpdateModel.MeasuredValue2 === true ? 1 : 0;
                    }
                    if ($scope.currentActivity.MeasurementUnitShortName3 === 'Yes/No') {
                        model.MeasuredValue3 = $scope.viewAddUpdateModel.MeasuredValue3 === true ? 1 : 0;
                    }
                    if (!$scope.currentActivity.MeasurementName1)
                        model.MeasuredValue1 = '';
                    if (!$scope.currentActivity.MeasurementName2)
                        model.MeasuredValue2 = '';
                    if (!$scope.currentActivity.MeasurementName3)
                        model.MeasuredValue3 = '';

                }
                else {
                    model.MeasuredValue1 = '';
                    model.MeasuredValue2 = '';
                    model.MeasuredValue3 = '';
                }

                API.post('/activitybuilder/PlayerDailyActivityLogUpdate', model).then(function (data) {
                    initViewAddUpdateModel();
                    $scope.getActivityLogDataBeetWeenDate($scope._currentPlayerInfo.PlayerId);
                    $scope.LogEntryAddUpdateSliderCloseBtn();
                });
            };

            global.sliderResize();
        }]);
})(angular.module('AdminCoachModuleSPA'));