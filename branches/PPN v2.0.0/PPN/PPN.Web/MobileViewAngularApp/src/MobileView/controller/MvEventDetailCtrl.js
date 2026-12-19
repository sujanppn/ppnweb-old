(function (module) {
    module.controller('MvEventDetailCtrl', ['$scope', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService',
        function ($scope, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService) {

            $scope.signupTextValue = "";
            $scope.signUpBtnText = "";

            $scope.userType = window.GlbUserType;
            var _orgId = 0;

            if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
                _orgId = window.GlbOrganizationId;
            } else {
                //for browser ..
                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    _orgId = localStorage['_OrgId'];
                }
            }

            $scope._eventDetail = {};
            $scope._signUpRequired = {};

            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;

            $scope.dummyOrgLogoURLForReadOnly = baseURL + '/Content/images/dummy-org-img.jpg';

            $scope.availableSeats = '';

            $scope.isEventDetails = false;
            $scope.isEventFound = true;

            $scope.isProgramExecuteEnabled = false;
            $scope.programStatus = false;

            if ($scope.userType == 'coach' || $scope.userType == 'Coach') {
                $scope.isCoach = true;
                if (GlbCoachRole && GlbCoachRole == 'Org_Admin') {
                    $scope.isCoachAdmin = true;
                } else {
                    //for Browser test Case on Coach
                    //var roleList = JSON.parse(localStorage._Roles).ROLELIST;
                    //var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));
                    //if (currentOrg.RoleName == 'Org_Admin') {
                    //    $scope.isCoachAdmin = true;
                    //}
                }

                if (GlbCoachRole && GlbCoachRole == 'Org_Executive') {
                    $scope.isCoachExecutive = true;
                } else {
                    //for Browser test Case on Coach
                    //var roleList = JSON.parse(localStorage._Roles).ROLELIST;
                    //var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));
                    //if (currentOrg.RoleName == 'Org_Executive') {
                    //    $scope.isCoachExecutive = true;
                    //}
                }
            }
            if ($scope.userType == 'player' || $scope.userType == 'Player') {
                $scope.isPlayer = true;
            }
            $scope.detailParams = {
                EventMetaId: $routeParams.eventMetaId,
                OwnerOrganizationId: _orgId,
                UserTimezone: GlbUserTimeZoneOffSet,
            };
            $scope._selectedGroupEvents = [];
            var orgTransactionFeeSetting = [];
            function convertTextLinkToHtmlLinks(text) {
                var exp = /(\b(https?|ftp|file):\/\/[-A-Z0-9+&@#\/%?=~_|!:,.;]*[-A-Z0-9+&@#\/%=~_|])/ig;
                var text1 = text.replace(exp, "<a href='javascript:void(0);' onclick='openUrl(\"$1\")' >$1</a>");
                var exp2 = /(^|[^\/])(www\.[\S]+(\b|$))/gim;
                var temp = text1.replace(exp2, '$1<a href="javascript:void(0);">$2</a>');
                return temp;
            }
            var getEventDetailById = function () {
                API.getWithParams('/Scheduler/GetEventDetailByIdMobileView', $scope.detailParams, { ShowLoader: true }).then(function (data) {
                    if (data != undefined) {
                        $scope.isEventFound = true;
                        if (data.MaxMemberAllowed > 0) {
                            $scope.availableSeats = parseInt(data.MaxMemberAllowed) - data.SignupCount;
                        }
                        if ($scope.availableSeats <= 0) {
                            $scope.availableSeats = 0;
                        }
                        if (data.EventAcceptedFlag !== true) {
                            data.EventAcceptedFlag = false;
                        }
                        $scope._eventDetail = data;
                        $scope._eventDetail.Description = convertTextLinkToHtmlLinks($scope._eventDetail.Description);
                        $timeout(function () {
                            $(".description-wrapper pre").html($scope._eventDetail.Description);
                        }, 300);
                        //share event data across different slider
                        sharedEventDataService.resetData();
                        sharedEventDataService.setData($scope._eventDetail);
                        if (data.CanExecute === true) {
                            $scope.isProgramExecuteEnabled = true;
                        }
                        else {
                            $scope.isProgramExecuteEnabled = false;
                        }
                        $scope.programStatus = data.ProgramStatus;

                        if ($scope._eventDetail.RecurrenceRule) {
                            if (GlbEventStartDate && GlbEventEndDate) {
                                $scope._eventDetail.StartDate = GlbEventStartDate;
                                $scope._eventDetail.EndDate = GlbEventEndDate;
                            } else {
                            }
                        }
                        var sDate = moment.utc($scope._eventDetail.StartDateWithTimeZone.toString()).format('MM/DD/YYYY');
                        var eDate = moment.utc($scope._eventDetail.EndDateWithTimeZone.toString()).format('MM/DD/YYYY');
                        if (sDate == eDate) {
                            $scope._eventDetail.EventDate = $scope._eventDetail.StartDateWithTimeZone;
                        } else {
                            $scope._eventDetail.EventDate = '';
                        }

                        if (data.RecurrenceRule != null && data.RecurrenceRule != "") {
                            $scope.signupTextValue = "Sign Up For All Series";
                            $scope.signUpBtnText = "For All Series";
                        }
                        else {
                            $scope.signupTextValue = "Sign Up";
                            $scope.signUpBtnText = "";
                        }

                        $scope.isEventDetails = true;
                    }
                    else {
                        $scope.isEventFound = false;
                    }
                    orgTransactionFeeSetting = [];
                    var getPPNTransactionFeeSetting = function (orgId) {
                        var ownerOrgId = orgId;
                        if (ownerOrgId && ownerOrgId !== '0') {
                            API.get("/organization/GetPPNTransactionFee/" + ownerOrgId, { ShowLoader: true }).then(function (res) {
                                if (res.Data && res.Data.length) {
                                    orgTransactionFeeSetting = res.Data;
                                    try {
                                        orgTransactionFeeSetting.sort(function (a, b) { return a.UptoCost - b.UptoCost });
                                    } catch (e) {

                                    }
                                }
                            });
                        }
                    }
                    getPPNTransactionFeeSetting($scope._eventDetail.OwnerOrganizationId);
                    if (data.IsSeriesIndividual == true) {
                        $("#select-all-grp-events").prop("checked", false);
                        $scope.isGrpEvtAllSelected = false;
                    }

                }, function (status) {
                    if (status == 401 || status == '401') {
                        try {
                            PPN.onAuthFailure();
                            getEventDetailById();
                        } catch (e) {

                        }
                    }
                    $scope.isEventFound = false;
                });
            };

            if ($routeParams.eventMetaId && $routeParams.eventMetaId !== '0') {
                getEventDetailById();
            };

            var joinEvent = function (joinType, eventMetaId) {

                var messageType = '';
                switch (joinType) {
                    case "A":
                        messageType = 'Are you sure you want to attend this event?';
                        break;
                    case "S":
                        messageType = 'Are you sure you want to sign up for this event?'
                        break;
                    case "W":
                        messageType = 'Are you sure you want to sign up for waiting list?'
                        break;
                    case "I":
                        messageType = 'Are you sure you are interested in this event?'
                        break;
                    default:
                        break;
                }

                confirm(messageType, function (done) {
                    if (done) {
                        var signupUrl = "", saveObj = {};
                        if ($scope._eventDetail.IsSeriesIndividual && $scope._eventDetail.IsSeriesIndividual == true && joinType != 'I') {
                            signupUrl = "/Scheduler/MultipleEventSignupUpdate";
                            var eventIds = [];
                            if (eventMetaId && eventMetaId !== '0') {
                                eventIds.push(eventMetaId);
                            }
                            else {
                                for (var i = 0; i < $scope._selectedGroupEvents.length; i++) {
                                    eventIds.push($scope._selectedGroupEvents[i].EventMetaId);
                                }
                            }
                            saveObj = {
                                EventMetaIds: eventIds,
                                AcceptType: joinType,
                                //UserId: localStorage["_UserId"]
                            };
                        }
                        else {
                            signupUrl = "/Scheduler/EventSignupUpdate";
                            saveObj = {
                                EventMetaId: $scope._eventDetail.EventMetaId,// $scope._signUpRequired.EventMetaId,
                                AcceptType: joinType,
                                //UserId: localStorage["_UserId"]
                            };
                        }

                        API.post(signupUrl, JSON.stringify(saveObj), { ShowLoader: true }).then(function (data) {
                            $scope._eventDetail.AcceptType = joinType;
                            switch (joinType) {
                                case "A":
                                    $scope._eventDetail.EventAcceptedFlag = true;
                                    break;
                                case "S":
                                    $scope._eventDetail.EventAcceptedFlag = true;
                                    $scope._eventDetail.SignupCount = $scope._eventDetail.SignupCount + 1;
                                    $scope.availableSeats = $scope._eventDetail.MaxMemberAllowed - $scope._eventDetail.SignupCount;
                                    break;
                                case "W":
                                    break;
                                case "I":
                                    break;
                                default:
                                    break;
                            }
                            if ($scope.availableSeats <= 0) {
                                $scope.availableSeats = 0;
                            }

                            //refresh event data
                            var detailParams = {
                                EventMetaId: $scope._eventDetail.EventMetaId,
                                UserTimezone: GlbUserTimeZoneOffSet,
                                OverrideByEventTimeZone: true
                            };
                            API.getWithParams('/Scheduler/GetEventDetailByIdMobileView', detailParams, { ShowLoader: true }).then(function (res) {
                                if (res.CanExecute === true) {
                                    $scope.isProgramExecuteEnabled = true;
                                }
                                else {
                                    $scope.isProgramExecuteEnabled = false;
                                }
                                $scope._eventDetail = res;

                                var sDate = moment.utc($scope._eventDetail.StartDateWithTimeZone.toString()).format('MM/DD/YYYY');
                                var eDate = moment.utc($scope._eventDetail.EndDateWithTimeZone.toString()).format('MM/DD/YYYY');

                                if (sDate == eDate) {
                                    $scope._eventDetail.EventDate = $scope._eventDetail.StartDateWithTimeZone;
                                    //$scope._eventDetail.EventDate = $scope._eventDetail.StartDate;
                                } else {
                                    $scope._eventDetail.EventDate = '';
                                }

                                if (data.RecurrenceRule != null && data.RecurrenceRule != "") {
                                    $scope.signupTextValue = "Sing Up For All Series";
                                    $scope.signUpBtnText = "For All Series";
                                }
                                else {
                                    $scope.signupTextValue = "Sign Up";
                                    $scope.signUpBtnText = "";
                                }

                            }, function (status) {
                                if (status == 401 || status == '401') {
                                    try {
                                        PPN.onAuthFailure();
                                        getEventDetailById();
                                    } catch (e) {

                                    }
                                }
                            });
                        });
                    }
                }, {
                    //"title": "Demo Confirm",
                    "buttons": {
                        "done": "Ok",
                        "cancel": "Cancel"
                    }
                });
            };

            $scope.joinEvent = function (joinType, eventMetaId) {
                joinEvent(joinType, eventMetaId);
            };

            var cancelEvent = function (joinType, eventMetaId) {
                confirm('Are you sure you want to cancel your signup?', function (done) {
                    if (done) {
                        var sendToObj = {};
                        sendToObj.EventMetaId = (eventMetaId > 0 && eventMetaId != '0') ? eventMetaId : $scope._eventDetail.EventMetaId;
                        API.post("/Scheduler/EventCancelSignup", JSON.stringify(sendToObj), { ShowLoader: true }).then(function (data) {
                            $scope._eventDetail.EventAcceptedFlag = false;
                            var detailParams = {
                                EventMetaId: $scope._eventDetail.EventMetaId,
                                UserTimezone: GlbUserTimeZoneOffSet,
                                OverrideByEventTimeZone: true
                            };
                            API.getWithParams('/Scheduler/GetEventDetailByIdMobileView', detailParams, { ShowLoader: true }).then(function (res) {
                                $scope._eventDetail.AcceptType = res.AcceptType;
                                if (res.CanExecute === true) {
                                    $scope.isProgramExecuteEnabled = true;
                                }
                                else {
                                    $scope.isProgramExecuteEnabled = false;
                                }
                                $scope._eventDetail = res;

                                var sDate = moment.utc($scope._eventDetail.StartDateWithTimeZone.toString()).format('MM/DD/YYYY');
                                var eDate = moment.utc($scope._eventDetail.EndDateWithTimeZone.toString()).format('MM/DD/YYYY');

                                if (sDate == eDate) {
                                    $scope._eventDetail.EventDate = $scope._eventDetail.StartDateWithTimeZone;
                                } else {
                                    $scope._eventDetail.EventDate = '';
                                }

                                if (res.RecurrenceRule != null && res.RecurrenceRule != "") {
                                    $scope.signupTextValue = "Sing Up For All Series";
                                    $scope.signUpBtnText = "For All Series";
                                }
                                else {
                                    $scope.signupTextValue = "Sign Up";
                                    $scope.signUpBtnText = "";
                                }

                            }, function (status) {
                                if (status == 401 || status == '401') {
                                    try {
                                        PPN.onAuthFailure();
                                        getEventDetailById();
                                    } catch (e) {

                                    }
                                }
                            });

                        });
                    }

                }, {
                    //"title": "Demo Confirm",
                    "buttons": {
                        "done": "Ok",
                        "cancel": "Cancel"
                    }
                });

            };

            $scope.executeProgram = function (eventMetaId, programTemplateId) {
                try {
                    if (programTemplateId && programTemplateId != '0') {
                        if ($scope.isPlayer) {
                            $location.path('/program/execute/' + eventMetaId);
                        } else {
                            $location.path('/program/executecoach/' + eventMetaId + '/' + programTemplateId);
                        }
                    } else {
                        alert('Program template not linked in this event.')
                    }
                } catch (e) {

                }
            };

            $scope.takeAttendance = function () {
                try {
                    PPN.goToTakeAttendance($scope._eventDetail.EventMetaId);
                } catch (e) {

                }
            };

            $scope.viewAttendance = function () {
                try {
                    PPN.goToViewAttendance($scope._eventDetail.EventMetaId, $scope._eventDetail.EventTitle);
                } catch (e) {

                }
            };

            //Survey
            $scope._openSurveyForm = function (surveyId, eventMetaId, eventTitle) {
                try {
                    PPN.goToSurvey(eventMetaId, surveyId);
                } catch (e) { }
            };

            $scope.payAndSignUp = function (autoSignUpForEvent) {
                var eventIds = [];
                for (var i = 0; i < $scope._selectedGroupEvents.length; i++) {
                    eventIds.push($scope._selectedGroupEvents[i].EventMetaId);
                }
                if (eventIds.length > 0) {
                    groupEventDataService.setEventListData(eventIds);
                } else {
                    groupEventDataService.resetEventListData();
                }
                var multipleEvents = false;
                if ($scope._eventDetail.IsSeriesIndividual === true) {
                    multipleEvents = true;
                    attendeesTotalFee = $scope._groupFeeSummary.AttendeesTotalFee;
                    $scope._eventDetail.WillPayByCash = 0;
                } else {
                    attendeesTotalFee = $scope._eventDetail.CheckOutPrice;
                }

                if ($scope._eventDetail.SingleFeeForGroupEvent === true) {
                    attendeesTotalFee = $scope._eventDetail.CheckOutPrice;
                }
                
                $location.path('/event/signup/' + $scope._eventDetail.EventMetaId + '/' + autoSignUpForEvent + '/' + $scope._eventDetail.WillPayByCash + '/' + multipleEvents + '/' + attendeesTotalFee);
            };

            //sCancel sign up
            $scope.cancelEvent = function (joinType, eventMetaId) {
                cancelEvent(joinType, eventMetaId);
            };
            $scope.viewEventDoc = function (docURL) {
                if (docURL) {
                    var fileName = docURL.substring(docURL.lastIndexOf("/") + 1, docURL.length);
                    PPN.downloadResource(docURL, fileName);
                } else {
                    alert('File Not Found !');
                }
            },
            setTimeout(function () {
                try {
                    // PPN.setToolbarTitle("Event Detail");
                } catch (e) {
                }
            }, 300);

            /** Group Events **/
            $scope.groupEventFee = 0;
            $scope.initGroupFeeSummary = function () {
                $scope._groupFeeSummary = {
                    CreditCardFee: 0.00,
                    TransactionFee: 0.00,
                    AttendeesTotalFee: 0.00,
                    OrgReceives: 0.00
                };
            };
            $scope.initGroupFeeSummary();
            $scope.onGroupEventSelect = function (evt) {
                if ($("#grp-event-" + evt.EventMetaId).prop("checked") === true) {
                    evt.IsGrpEvtSelected = true;
                    $scope._selectedGroupEvents.push(evt);
                    if (evt.PaidForEvent !== true) {
                        $scope.groupEventFee += evt.EventFee;
                        $scope._calculateGroupFeeSummary($scope.groupEventFee, $scope._eventDetail.CreditCardFeesByInvitee, $scope._eventDetail.TransactionFeesByInvitee);
                    }
                }
                else {
                    tempGrpIndex = global.getMatchedIndexByObject($scope._selectedGroupEvents, "EventMetaId", evt.EventMetaId);
                    $scope._selectedGroupEvents.splice(tempGrpIndex, 1);
                    evt.IsGrpEvtSelected = false;
                    if (evt.PaidForEvent !== true) {
                        $scope.groupEventFee -= evt.EventFee;
                        $scope._calculateGroupFeeSummary($scope.groupEventFee, $scope._eventDetail.CreditCardFeesByInvitee, $scope._eventDetail.TransactionFeesByInvitee);
                    }
                }
            }
            $scope.onGroupEventSelectAll = function (evtList) {
                if ($("#select-all-grp-events").prop("checked") === true) {
                    $scope.isGrpEvtAllSelected = true;
                    $scope._selectedGroupEvents = [];
                    $scope.groupEventFee = 0.00;
                    for (i = 0; i < evtList.length; i++) {
                        if (evtList[i].EventAcceptedFlag !== true && evtList[i].PaidForEvent !== true) {
                            evtList[i].IsGrpEvtSelected = true;
                            $scope._selectedGroupEvents.push(evtList[i]);
                            $("#grp-event-" + evtList[i].EventMetaId).prop("checked", true);
                            $scope.groupEventFee += evtList[i].EventFee;
                            $scope._calculateGroupFeeSummary($scope.groupEventFee, $scope._eventDetail.CreditCardFeesByInvitee, $scope._eventDetail.TransactionFeesByInvitee);
                        }
                    }
                }
                else {
                    $scope.isGrpEvtAllSelected = false;
                    for (i = 0; i < evtList.length; i++) {
                        evtList[i].IsGrpEvtSelected = false;
                        $("#grp-event-" + evtList[i].EventMetaId).prop("checked", false);
                    }
                    $scope.groupEventFee = 0.00;
                    $scope._selectedGroupEvents = [];
                    $scope.initGroupFeeSummary();
                    //$scope.initFeeSummary();
                }
            }

            $scope._calculateGroupFeeSummary = function (eventFee, creditCardFeesByInvitee, transactionFeesByInvitee) {

                $scope.initGroupFeeSummary();
                eventFee = parseFloat(eventFee);
                $scope._groupFeeSummary.AttendeesTotalFee = eventFee;

                if (orgTransactionFeeSetting.length) {

                    var a = orgTransactionFeeSetting.filter(function (p) { return eventFee > p.UptoCost });
                    var len = a.length;
                    if (orgTransactionFeeSetting.length === a.length) len = len - 1;

                    $scope._groupFeeSummary.TransactionFee = parseFloat(orgTransactionFeeSetting[len].TransactionFee);
                }
                else {
                    $scope._groupFeeSummary.TransactionFee = 0.00;
                }

                var tempTransactionFee = $scope._groupFeeSummary.TransactionFee;
                if (transactionFeesByInvitee !== true) {
                    tempTransactionFee = 0.00;
                }

                $scope._groupFeeSummary.CreditCardFee = parseFloat((eventFee + tempTransactionFee) * 3.5 / 100) + 0.30;

                if (creditCardFeesByInvitee === true) {
                    $scope._groupFeeSummary.AttendeesTotalFee = $scope._groupFeeSummary.AttendeesTotalFee + Math.round($scope._groupFeeSummary.CreditCardFee * 100) / 100;
                }

                if (transactionFeesByInvitee === true) {
                    $scope._groupFeeSummary.AttendeesTotalFee = $scope._groupFeeSummary.AttendeesTotalFee + Math.round($scope._groupFeeSummary.TransactionFee * 100) / 100;
                }
            }


            $scope.goToNetiveApp = function () {
                //call function here netive ..
                try {
                    PPN.exitEventDetail();
                } catch (e) {
                }
            };
            $timeout(function () {
                var btnNo = $('.read-only-btn-set').find('.btn').length;
                if (btnNo >= 2) {
                    $.each($('.read-only-btn-set').find('.btn'), function (k, v) {
                        if (k == 0) {
                            $(this).css({ 'max-width': '48% !important', 'float': 'left' });
                        } else if (k == 1) {
                            $(this).css({ 'max-width': '48% !important', 'float': 'right' });

                        } else {
                            $(this).css({ 'width': '100% !important' });
                        }
                    });
                }
                $timeout(function () {
                    $('.read-only-btn-set').css({ 'visibility': 'visible' });
                }, 1000);
            }, 2000);

        }]);

})(angular.module('MobileViewModule'));