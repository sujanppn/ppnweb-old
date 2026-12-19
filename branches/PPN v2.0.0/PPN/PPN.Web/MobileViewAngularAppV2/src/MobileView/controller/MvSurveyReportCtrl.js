(function (module) {
    module.controller('MvSurveyReportCtrl', ['$scope', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService',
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
            //--------------------------------------------------------
            var _currentDate = new Date();
            $scope._pageNumber = 1;
            $scope._pageSize = 5;

            $scope._surveyReportList = [];


            var date = new Date();
            var currentYear = date.getFullYear();
            var currentMonth = date.getMonth() + 1;

            $scope.month = '';
            $scope.year = '';
            $scope.month = currentMonth;
            $scope.year = currentYear;

            var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
            $scope._monthStartDate = $scope.month + '/' + 1 + '/' + $scope.year;
            $scope._monthEndDate = moment(lastDay.toString()).format('MM/DD/YYYY');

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
            var startYear = 2016;
            $scope.listOfYear = [];
            var createYears = function () {

                for (var i = startYear; i <= (currentYear + 1); i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            }; createYears();
            $scope._availabilityReportUserListHistory = [];
            //Search startDate creation..
            $scope.selectedYearS = currentYear;
            $scope.selectedMonthS = $scope._month[new Date().getMonth()];
            $scope.selectedMonthNumS = (new Date().getMonth() + 1);
            $scope.createSDate = function () {
                $scope.searchSDate = $scope.selectedMonthNumS + '/' + 1 + '/' + $scope.selectedYearS;
                $scope._monthStartDate = $scope.searchSDate;
                var lastDay = new Date(parseInt($scope.selectedYearS), parseInt($scope.selectedMonthNumS), 0);
                $scope._monthEndDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            };
            $scope.getSelectedItemMonthS = function (monthName) {
                var index = $scope._month.indexOf(monthName);
                $scope.selectedMonthS = monthName;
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
            //$scope.selectedYearE = currentYear;
            //$scope.selectedMonthE = $scope._month[date.getMonth()];
            //$scope.selectedMonthNumE = currentMonth;
            //$scope.createEDate = function () {
            //    var lastDay = new Date(parseInt($scope.selectedYearE), parseInt($scope.selectedMonthNumE), 0);
            //    $scope.searchEDate = moment(lastDay.toString()).format('MM/DD/YYYY');;
            //};
            //$scope.getSelectedItemMonthE = function (index, monthName) {
            //    $scope.selectedMonthE = monthName;
            //    $scope.selectedMonthNumE = index + 1;
            //    $scope.createEDate();
            //};
            //$scope.getSelectedItemYearE = function (year) {
            //    $scope.selectedYearE = year;
            //    $scope.createEDate();
            //};
            //$scope.createEDate();
            //Search EndDate creation...


            // $scope.currentMonthIndex = date.getMonth();
            // $scope.currentMonthName = $scope._month[date.getMonth()];

            //$scope.nextDate = function () {
            //    $scope.currentMonthIndex++;
            //    if ($scope.currentMonthIndex > 11) {
            //        $scope.year = $scope.year + 1;
            //        $scope.currentMonthIndex = 0;
            //    }
            //    $scope.currentMonthName = $scope._month[$scope.currentMonthIndex];
            //    var monthNumber = $scope.currentMonthIndex + 1;
            //    var lastDay = new Date(parseInt($scope.year), parseInt(monthNumber), 0);
            //    $scope._monthStartDate = monthNumber + '/' + 1 + '/' + $scope.year;
            //    $scope._monthEndDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            //    _getSurveyReportList();
            //};

            //$scope.prevDate = function () {
            //    $scope.currentMonthIndex--;
            //    if ($scope.currentMonthIndex < 0) {
            //        $scope.year = $scope.year - 1;
            //        $scope.currentMonthIndex = 11;
            //    }
            //    $scope.currentMonthName = $scope._month[$scope.currentMonthIndex];
            //    var monthNumber = $scope.currentMonthIndex + 1;
            //    var lastDay = new Date(parseInt($scope.year), parseInt(monthNumber), 0);
            //    $scope._monthStartDate = monthNumber + '/' + 1 + '/' + $scope.year;
            //    $scope._monthEndDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            //    _getSurveyReportList();
            //};

            $scope._surveyInviteeList = [];
            $scope._lookupEventList = [];
            $scope._surveyData = [];
            $scope._surveyTotals = {};
            $scope._selectedInvitees = [];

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

            $scope._selectedSurveyItem = {};

            var mobileSurveyFoo2AccordionInit = function () {
                //$('#foo2').carouFredSel({
                //    auto: false,
                //    responsive: true,
                //    width: '100%',
                //    scroll: 1,
                //    items: {
                //        width: 400,
                //        //	height: '30%',	//	optionally resize item-height
                //        visible: {
                //            min: 1,
                //            max: 1
                //        }
                //    },
                //    prev: '#prev2',
                //    next: '#next2',
                //    pagination: "#pager2",
                //    mousewheel: false,
                //    swipe: {
                //        onMouse: false,
                //        onTouch: false
                //    }
                //});
                //$('.activity-section-accr-header').on('click', function () {
                //    $(this).find('i.fa').toggleClass('fa-chevron-down fa-chevron-up');
                //    $(this).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
                //});
            };

            var surveyPlayerListSliderInit = function () {
                //$('#foo3').carouFredSel({
                //    auto: false,
                //    responsive: true,
                //    width: '100%',
                //    scroll: 1,
                //    items: {
                //        width: 400,
                //        //	height: '30%',	//	optionally resize item-height
                //        height: 50,
                //        visible: {
                //            min: 1,
                //            max: 1
                //        }
                //    },
                //    prev: '#prev3',
                //    next: '#next3',
                //    pagination: "#pager3",
                //    mousewheel: false,
                //    swipe: {
                //        onMouse: false,
                //        onTouch: false
                //    }
                //});
                //$('.activity-section-accr-header').on('click', function () {
                //    $(this).find('i.fa').toggleClass('fa-chevron-down fa-chevron-up');
                //    $(this).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
                //});
            }

            $scope._getSurveyReportList = function () {

                var filterOptions = {
                    OrganizationId: _orgId,
                    PageNumber: $scope._pageNumber,
                    PageSize: $scope._pageSize,
                    FromDate: $scope._monthStartDate,
                    ToDate: $scope._monthEndDate,
                    UserTimezone: $scope._userTimeZoneOffSet,
                    ShowAll: 1
                };

                API.getWithParams('/report/SurveyEventListByFilterV2', filterOptions, { ShowLoader: true }).then(function (data) {
                    $scope._surveyReportList = [];
                    if (data && data.Data.SurveyEventList) {
                        angular.copy(data.Data.SurveyEventList, $scope._surveyReportList);
                        $timeout(function () {
                            mobileSurveyFoo2AccordionInit();
                        }, 500);
                    }

                }, function (err) {
                });
            }; $scope._getSurveyReportList();

            var handleFilterInviteeStates = function () {
                if (!$scope._selectedInvitees.length) {
                    $scope._showReport = false;
                    $scope._surveyData = [];
                    $scope._surveyTotals = {};
                    $scope.noReportFound = true;
                }
                else {
                    $scope._showReport = true;
                    $scope.noReportFound = false;
                }
            };

            var selectAllInviteeInitially = function () {
                var _selectedInvitees = [];
                var invList = $scope._surveyInviteeList;
                for (var i = 0; i < invList.length; i++) {
                    _selectedInvitees.push({
                        IsChecked: true,
                        SubmittedDate: invList[i].SubmittedDate,
                        UserFullName: invList[i].UserFullName,
                        UserId: invList[i].UserId,
                        UserProfileImage: invList[i].UserProfileImage,
                        UserSurveyId: invList[i].UserSurveyId
                    });
                    $scope._surveyInviteeList[i].IsChecked = true;
                }
                $scope.getSurveyReportOfInvitees(_selectedInvitees);
            };

            $scope.getSurveyReportOfInvitees = function (_selectedInvitees) {

                var eventMetaId = $scope._selectedSurveyItem.EventMetaId;
                $scope._selectedInvitees = _selectedInvitees;
                handleFilterInviteeStates();
                if (!eventMetaId || eventMetaId === '0') {
                    return;
                }
                if (!$scope._selectedInvitees.length) {
                    return;
                }
                var playerUserIds = [];
                angular.forEach($scope._selectedInvitees, function (obj, k) {
                    playerUserIds.push(obj.UserId);
                });
                var params = {
                    eventMetaId: eventMetaId,
                    playerUserIds: playerUserIds.toString()
                };
                API.getWithParams('/report/GetSurveyReport', params).then(function (data) {
                    if (data && data.Data) {
                        $scope._surveyData = data.Data.PlayerReports;
                        $scope._surveyTotals = data.Data.Totals;
                        // buildHtmlForSurveyFootable();
                    }
                });
            }

            $scope.getSurveyInviteeList = function (item) {
                var eventMetaId = item.EventMetaId;
                if (!eventMetaId || eventMetaId === '0') {
                    $scope._surveyInviteeList = [];
                    $scope._selectedSurveyName = "";
                    return;
                }

                $scope._selectedSurveyName = item.SurveyName;
                var params = {
                    EventMetaId: eventMetaId,
                    SurveyId: item.SurveyId,
                    PageSize: 100,
                    PageNumber: 1,
                    Field: "UserFullName",
                    Dir: "asc",
                    ShowAll: 1
                };
                API.getWithParams('/Survey/GetSurveyUserList', params).then(function (data) {
                    if (data && data.Data) {
                        $scope._surveyInviteeList = data.Data.SurveyUserListModel;
                        $scope._selectedInvitees = [];
                        handleFilterInviteeStates();
                        selectAllInviteeInitially();
                    }
                });
            };

            $scope._groupEventList = [];

            $scope.getPlayeListOfSurvey = function (item, idx) {
                angular.copy(item, $scope._selectedSurveyItem);
                if (item.RecurrenceCount > 1) {

                    var filterOptions = {
                        OrganizationId: _orgId,
                        PageNumber: $scope._pageNumber,
                        PageSize: $scope._pageSize,
                        FromDate: $scope._monthStartDate,
                        ToDate: $scope._monthEndDate,
                        UserTimezone: $scope._userTimeZoneOffSet,
                        ShowAll: 1,
                        ParentEventId: item.ParentEventId
                    };

                    API.getWithParams('/report/SurveyEventListByFilterV2', filterOptions, true).then(function (data) {

                        if (data && data.Data.SurveyEventList) {
                            angular.copy(data.Data.SurveyEventList, $scope._groupEventList);
                        }

                    }, function (err) {
                    });


                } else {

                    $scope.getSurveyInviteeList(item);
                    initSlider.callSlider('#surveyPlayerList');
                    $timeout(function () {
                        surveyPlayerListSliderInit();
                    }, 1000)
                }
            };

            $scope._sentReminderOk = function () {
                $('#confirmAlertModal').modal('hide');


                API.post('/Survey/SendReminder/', $scope._selectedSurveyItem.EventMetaId, { ShowSuccessMessage: false }).then(function (data) {
                    $("#alertMszId").css("display", "block");
                    $('#msgTextId').text('');
                    $('#msgTextId').text(data.Message[0].Value);
                    $("#success-alert").alert();
                    $("#success-alert").fadeTo(2000, 500).slideUp(500, function () {
                        $("#success-alert").slideUp(500);
                    });
                });

            };


            $scope._sentReminder = function () {

                //confirm('Send reminder to players who has not completed survey?', function (yes) {
                //    if (yes) {
                //        API.post('/Survey/SendReminder/', $scope._selectedSurveyItem.EventMetaId, { ShowSuccessMessage: false }).then(function (data) {
                //            $("#alertMszId").css("display", "block");
                //            $('#msgTextId').text('');
                //            $('#msgTextId').text(data.Message[0].Value);
                //            $("#success-alert").alert();
                //            $("#success-alert").fadeTo(2000, 500).slideUp(500, function () {
                //                $("#success-alert").slideUp(500);
                //            });
                //        });
                //    }
                //}, {
                //    "buttons": {
                //        "cancel": "Cancel",
                //        "done": "Ok",
                //    }
                //    });


                var confirmMsg = "Send reminder to players who has not completed survey?";
                var okBtn = "";

                okBtn = '<span class="custom-action-btn btn-ok"';
                okBtn += "ng-click=_sentReminderOk()";
                okBtn += "> Ok</span>";

                $("#messageBodyId").html("").append(confirmMsg);
                $("#saveBtnAppend").html("").append(okBtn);
                $compile($("#confirmAlertModal").contents())($scope);
                $('#confirmAlertModal').modal('show');

            };

            $scope.goToNetiveApp = function () {
                //call function here netive ..
                try {
                    PPN.exitReportDetail();
                } catch (e) {
                }
                try {
                    var obj = {
                        FunctionName: "ExitSurveyReportDetail",
                        EventMetaId: "",
                        EventTitle: "",
                        SurveyId: ""
                    };
                    PPN.exitWebView(JSON.stringify(obj));
                } catch (e) {

                }
            };

            $scope.callAccordion = function (id) {
                $(id).find('.survey-info-section-down-up >span.svg-img').toggleClass('svg-down-arrow-img svg-up-arrow-img');
                $(id).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
            }
        }]);

})(angular.module('MobileViewModule'));