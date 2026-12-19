
(function (module) {


    module.controller('JoinEventDetailCtrl', ['$scope', 'API', '$location', 'SchedulerService', '$timeout', function ($scope, API, $location, SchedulerService, $timeout) {

        var init = function () {
            $('#notification-details').modal('hide');
        };
        init();

        $scope.dummyOrgLogoURLForReadOnly = baseURL + "/Content/images/dummy-org-img.jpg";

        var eventID = '';
        var path = $location.search();

        if (path.eid !== '' && typeof path.eid !== 'undefined') {
            eventID = path.eid;
        };

        var _orgId = 0;
        $scope._isAdminExec = false;
        if (localStorage['_OrgId']) {
            _orgId = localStorage['_OrgId'];
            var roleName = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'RoleName');
            if (roleName === 'Org_Admin' || roleName === 'Org_Executive') {
                $scope._isAdminExec = true;
            }
            else {
                $scope._isAdminExec = false;
            }
        }

        $scope.isHideItems = false;

        $scope.availableSeats = 0;
        $scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';

        $scope.detailParams = {
            EventMetaId: eventID,
            OwnerOrganizationId: _orgId,
            UserTimezone: global.userTimezoneOffset
        };
        function convertTextLinkToHtmlLinks(text) {
            var exp = /(\b(https?|ftp|file):\/\/[-A-Z0-9+&@#\/%?=~_|!:,.;]*[-A-Z0-9+&@#\/%=~_|])/ig;
            var text1 = text.replace(exp, "<a href='$1' target='_blank'>$1</a>");
            var exp2 = /(^|[^\/])(www\.[\S]+(\b|$))/gim;
            return text1.replace(exp2, '$1<a target="_blank" href="http://$2">$2</a>');
        }

        var getEventDetailById = function () {

            //API.get("/Scheduler/GetEvents?eventMetaId=" + eventID + "&UserTimezone=" + userTimezone).then(function (data) {
            API.getWithParams('/Scheduler/GetEventDetailById', $scope.detailParams, { ShowLoader: true }).then(function (data) {
                //console.log(data);              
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
                    $scope.PaymentStatusCheck = false;

                    //pre-check the selected event in multiple event case
                    if (data.EventList && data.EventList.length) {
                        for (var i = 1; i < data.EventList.length; i++) {
                            if (data.EventList[i].PaymentStatusLookupName !== data.EventList[0].PaymentStatusLookupName) {
                                $scope.PaymentStatusCheck = true;
                            } else (data.EventList[i].PaymentStatusLookupName === data.EventList[0].PaymentStatusLookupName)
                            {
                                if (data.EventList[i].EventAcceptedFlag !== data.EventList[0].EventAcceptedFlag) {
                                    $scope.PaymentStatusCheck = true;
                                }
                            }
                        }

                        var selectedEvtIdx = global.getMatchedIndexByObject(data.EventList, 'EventMetaId', data.EventMetaId);
                        if (selectedEvtIdx > -1) {
                            data.EventList[selectedEvtIdx].IsGrpEvtSelected = true;
                            $timeout(function () {
                                $("#grp-event-" + data.EventMetaId).prop("checked", true);
                                $scope.onGroupEventSelect(data.EventList[selectedEvtIdx]);
                            }, 999);
                        }
                    }

                    $scope._eventDetail = data;


                    var sDate = moment($scope._eventDetail.StartDate.toString()).format('MM/DD/YYYY');
                    var eDate = moment($scope._eventDetail.EndDate.toString()).format('MM/DD/YYYY');

                    if (sDate == eDate) {
                        $scope._eventDetail.EventDate = $scope._eventDetail.StartDate;
                    } else {
                        $scope._eventDetail.EventDate = '';
                    }

                    $scope._eventDetail.Description = convertTextLinkToHtmlLinks($scope._eventDetail.Description);
                    $timeout(function () {
                        $(".description-wrapper pre").html($scope._eventDetail.Description);
                    }, 300);

                    localStorage.removeItem('_JoinToEventMetaId');
                }
                else {
                    $scope.isEventFound = false;
                }

            }, function (res) {
                $scope.isEventFound = false;
            });

        };

        if (eventID !== '' && eventID !== '0') {
            getEventDetailById();
        }


        $scope._signUpRequired = {
            EventMetaId: eventID,
            SignedUp: null,
            AttendingFlag: null
        };

        // Event Sign up 
        $scope.joinEvent = function (joinType, eventMetaId) {

            SchedulerService.joinEvent($scope, joinType, false, eventMetaId);
        }
        // Cancel sign up
        $scope.cancelEvent = function (joinType, eventMetaId) {
            SchedulerService.cancelEvent($scope, joinType, 0, eventMetaId);
        };
        $scope.cancelEventForUser = function (joinType, userId) {
            SchedulerService.cancelEvent($scope, joinType, userId);
            setTimeout(function () {
                global.overlayFix('.k-widget.k-window.k-state-focused');
            }, 500);
        };

        $scope.showWhoAreSigning = function () {
            SchedulerService.getWhoAreSigningList($scope);
            SchedulerService.getInviteeListByStatus($scope);

            //get the maxm z-index of the respective div or elm
            var index = parseInt(global.findHighestZIndex('.popupSlide'));
            $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
            $('.modal-content.second-popup').css({ 'z-index': index + 3 });

        };

        /*$scope.showWhoAreSigning = function () {

            var userTimezone = global.userTimezoneOffset;
            API.get("/Scheduler/GetEventAttendingPeople?eventMetaId=" + eventID + "&userTimeZone=" + userTimezone).then(function (data) {
                $scope.SignUpRequiredList = data;
                $scope.baseURL = apiBaseURL;
                $('#sign_up_required').modal('show');

                //get the maxm z-index of the respective div or elm
                var index = parseInt(global.findHighestZIndex('.popupSlide'));
                $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
                $('.modal-content.second-popup').css({ 'z-index': index + 3 });

            });
        };*/

        //Event Payment
        $scope.payAndSignUpSingle = function (autoSignUpForEvent) {

            var evtPaySlider = function () {
                //$("#radOnlyEvent").modal("hide");
                $scope.$broadcast('openEventPaymentSlider', {
                    EventMetaId: $scope._eventDetail.EventMetaId,
                    EventTitle: $scope._eventDetail.EventTitle,
                    TotalAmount: $scope._eventDetail.CheckOutPrice,
                    StartDate: $scope._eventDetail.StartDate,
                    EndDate: $scope._eventDetail.EndDate,
                    Location: $scope._eventDetail.Location,
                    AutoSignUpForEvent: autoSignUpForEvent,
                    OrganizationLogo: $scope._eventDetail.OrganizationLogo,
                    HideWillPayByCashBtn: ($scope._eventDetail.WillPayByCash === 1 || $scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                    MultipleEvents: false,
                    OwnerOrganizationId: $scope._eventDetail.OwnerOrganizationId,
                });
            }
            evtPaySlider();
        }

        $scope.payAndSignUp = function (autoSignUpForEvent) {

            if ($scope._eventDetail.IsSeriesIndividual === true) {
                var evtPaySlider = function () {
                    //$("#radOnlyEvent").modal("hide");
                    var eventIds = [];
                    //eventIds.push($scope._eventDetail.EventMetaId);
                    for (var i = 0; i < $scope._selectedGroupEvents.length; i++) {
                        eventIds.push($scope._selectedGroupEvents[i].EventMetaId);
                    }
                    $scope.$broadcast('openEventPaymentSlider', {
                        EventMetaIds: eventIds,
                        EventTitle: $scope._eventDetail.EventTitle,
                        //  TotalAmount: $scope._groupFeeSummary.AttendeesTotalFee,
                        TotalAmount: ($scope._eventDetail.SingleFeeForGroupEvent == true) ? $scope._eventDetail.CheckOutPrice : $scope._groupFeeSummary.AttendeesTotalFee,
                        StartDate: $scope._eventDetail.StartDate,
                        EndDate: $scope._eventDetail.EndDate,
                        Location: $scope._eventDetail.Location,
                        AutoSignUpForEvent: autoSignUpForEvent,
                        OrganizationLogo: $scope._eventDetail.OrganizationLogo,
                        //HideWillPayByCashBtn: ($scope._eventDetail.WillPayByCash === 1 || $scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                        HideWillPayByCashBtn: ($scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                        MultipleEvents: true,
                        SingleFeeForGroupEvent: $scope._eventDetail.SingleFeeForGroupEvent,
                        OwnerOrganizationId: $scope._eventDetail.OwnerOrganizationId,
                    });
                }
                evtPaySlider();
            }
            else {
                $scope.payAndSignUpSingle(autoSignUpForEvent);
            }

        }

        // Pay and SignUp Individual For the Event // Santosh
        $scope.payAndSignUpSingleEvent = function (eventId, autoSignUpForEvent) {
            if ($scope._eventDetail.IsSeriesIndividual === true) {
                var evtPaySlider = function () {
                    var eventIds = [];
                    eventIds.push(eventId);

                    $scope.$broadcast('openEventPaymentSlider', {
                        EventMetaIds: eventIds,
                        EventTitle: $scope._eventDetail.EventTitle,
                        //TotalAmount: $scope._groupFeeSummary.AttendeesTotalFee,
                        TotalAmount: ($scope._eventDetail.SingleFeeForGroupEvent == true) ? $scope._eventDetail.CheckOutPrice : $scope._groupFeeSummary.AttendeesTotalFee,
                        StartDate: $scope._eventDetail.StartDate,
                        EndDate: $scope._eventDetail.EndDate,
                        Location: $scope._eventDetail.Location,
                        AutoSignUpForEvent: autoSignUpForEvent,
                        OrganizationLogo: $scope._eventDetail.OrganizationLogo,
                        //HideWillPayByCashBtn: ($scope._eventDetail.WillPayByCash === 1 || $scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                        HideWillPayByCashBtn: ($scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                        MultipleEvents: true,
                        SingleFeeForGroupEvent: $scope._eventDetail.SingleFeeForGroupEvent,
                        ParentEventMetaId: $scope._eventDetail.EventMetaId
                    });

                }
                evtPaySlider();
            }
            else {
                $scope.payAndSignUpSingle(autoSignUpForEvent);
            }
        }


        $scope.$on('callJoinEventDetailsCtrl', function (event, data) {
            $scope.detailParams.EventMetaId = data.EventMetaId;
            $scope.detailParams.OwnerOrganizationId = _orgId;
            $scope.detailParams.UserTimezone = global.userTimezoneOffset;
            $scope.detailParams.UserId = data.UserId;
            $scope.isHideItems = true;
            getEventDetailById();
        });

        $scope.viewEventDoc = function (docURL) {


            window.open(docURL, "_blank");
        };

        SchedulerService.commonServices($scope);


    }]);

})(angular.module('AdminCoachModuleSPA'));