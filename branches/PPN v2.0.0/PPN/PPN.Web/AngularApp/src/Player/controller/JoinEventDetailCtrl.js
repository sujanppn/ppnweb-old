
(function (module) {

    module.controller('JoinEventDetailCtrl', ['$scope', 'API', '$location', '$timeout', 'SchedulerService',
        function ($scope, API, $location, $timeout, SchedulerService) {

            window.document.title = "Event";

            var init = function () {
                $('#notification-details').modal('hide');
            }; init();

            var eventID = '';
            var path = $location.search();

            if (path.eid !== '' && typeof path.eid !== 'undefined') {
                eventID = path.eid;
            }

            $scope.isEventFound = true;

            var _orgId = 0;
            if (localStorage['_OrgId'] !== undefined) {
                _orgId = localStorage['_OrgId'];
            }
            $scope.dummyOrgLogoURLForReadOnly = '/Content/images/dummy-org-img.jpg';
            $scope.isProgramExecuteEnabled = false;
            $scope.programStatus = false;

            function convertTextLinkToHtmlLinks(text) {
                var exp = /(\b(https?|ftp|file):\/\/[-A-Z0-9+&@#\/%?=~_|!:,.;]*[-A-Z0-9+&@#\/%=~_|])/ig;
                var text1 = text.replace(exp, "<a href='$1' target='_blank'>$1</a>");
                var exp2 = /(^|[^\/])(www\.[\S]+(\b|$))/gim;
                return text1.replace(exp2, '$1<a target="_blank" href="http://$2">$2</a>');
            }

            var callBackFunction = function () {
                SchedulerService.refreshEventDetail(eventID, $scope);
            };



            if (eventID !== '' && eventID !== '0') {

                //var userTimezone = new Date().getTimezoneOffset() * (-1);
                $scope.availableSeats = 0;
                $scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';

                var getEventDetailById = function () {

                    $scope.detailParams = {
                        EventMetaId: eventID,
                        OwnerOrganizationId: _orgId,
                        UserTimezone: global.userTimezoneOffset
                    };

                    API.getWithParams('/Scheduler/GetEventDetailById', $scope.detailParams, { ShowLoader: true }).then(function (data) {
                        console.log(data);

                        alert('hsdrfer');
                        
                        if (data) {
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

                            //pre-check the selected event in multiple event case
                            if (data.EventList && data.EventList.length) {
                                var selectedEvtIdx = global.getMatchedIndexByObject(data.EventList, 'EventMetaId', data.EventMetaId);
                                if (selectedEvtIdx > -1) {
                                    data.EventList[selectedEvtIdx].IsGrpEvtSelected = true;
                                    $timeout(function () {
                                        $("#grp-event-" + data.EventMetaId).prop("checked", true);
                                        $scope.onGroupEventSelect(data.EventList[selectedEvtIdx]);
                                    }, 99);
                                }
                            }

                            $scope._eventDetail = data;

                            $scope._eventDetail.Description = convertTextLinkToHtmlLinks($scope._eventDetail.Description);

                            if ($scope._eventDetail.TournamentUrl.indexOf("http") < 0) {
                                
                                $scope._eventDetail.TournamentUrl = ("http://" + $scope._eventDetail.TournamentUrl);
                           

                            }

                          
                            $timeout(function () {
                                $(".description-wrapper pre").html($scope._eventDetail.Description);
                            }, 300);

                            if (data.CanExecute === true) {
                                $scope.isProgramExecuteEnabled = true;
                            }
                            else {
                                $scope.isProgramExecuteEnabled = false;
                            }
                            $scope.programStatus = data.ProgramStatus;


                            var sDate = moment($scope._eventDetail.StartDate.toString()).format('MM/DD/YYYY');
                            var eDate = moment($scope._eventDetail.EndDate.toString()).format('MM/DD/YYYY');

                            if (sDate == eDate) {
                                $scope._eventDetail.EventDate = $scope._eventDetail.StartDate;
                            } else {
                                $scope._eventDetail.EventDate = '';
                            }
                            localStorage.removeItem('_JoinToEventMetaId');
                        }
                        else {
                            $scope.isEventFound = false;
                        }

                    }, function (res) {
                        $scope.isEventFound = false;
                    });

                };
                //getEventDetailById();

                SchedulerService.refreshEventDetail(eventID, $scope);

                $scope._signUpRequired = {
                    EventMetaId: eventID,
                    SignedUp: null,
                    AttendingFlag: null
                };

                var hasPlayerSportsInfo = function () {
                    var bool = false;
                    if (localStorage['_PlayerSports']) {
                        var spt = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_PlayerSports']), 'SportsId', $scope._eventDetail.EventSportsId, 'SportsName');
                        if (spt) {
                            bool = true;
                        }
                    }
                    return bool;
                };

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
                        if (hasPlayerSportsInfo()) {
                            evtPaySlider();
                        }
                        else {
                            dialogService.showDialog("Confirmation", "You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". This will create a new sport profile.")
                                .then(function () {
                                    // Yes
                                    evtPaySlider();
                                }, function () {
                                    //No
                                });
                        }
                    }
                    else {
                        $scope.payAndSignUpSingle(autoSignUpForEvent);
                    }
                }

                //Event signup
                $scope.joinEvent = function (joinType, eventMetaId) {

                    if (hasPlayerSportsInfo()) {
                        SchedulerService.joinEvent($scope, joinType, false, eventMetaId);
                    }
                    else if (confirm("You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". Do you want to create a new sport profile and sign up for this event?")) {
                        SchedulerService.joinEvent($scope, joinType, true, eventMetaId);
                    }
                };
                //Event cancel signup
                $scope.cancelEvent = function (joinType, eventMetaId) {
                    SchedulerService.cancelEvent($scope, joinType, 0, eventMetaId);
                };

                $scope.showWhoAreSigning = function () {

                    API.get("/Scheduler/GetEventAttendingPeople?eventMetaId=" + eventID).then(function (data) {
                        $scope.SignUpRequiredList = data;
                        $scope.baseURL = apiBaseURL;
                        $('#sign_up_required').modal('show');
                        //get the maxm z-index of the respective div or elm
                        var index = parseInt(global.findHighestZIndex('.popupSlide'));
                        $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
                        $('.modal-content.second-popup').css({ 'z-index': index + 3 });
                    });
                };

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
                            MultipleEvents: false
                        });
                    }
                    if (hasPlayerSportsInfo()) {
                        evtPaySlider();
                    }
                    else if (confirm("You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". This will create a new sport profile.")) {
                        evtPaySlider();
                    }
                };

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
                        if (hasPlayerSportsInfo()) {
                            evtPaySlider();
                        }
                        else {
                            dialogService.showDialog("Confirmation", "You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". This will create a new sport profile.")
                                .then(function () {
                                    // Yes
                                    evtPaySlider();
                                }, function () {
                                    //No
                                });
                        }
                    }
                    else {
                        $scope.payAndSignUpSingle(autoSignUpForEvent);
                    }
                };

                // Program execute
                $scope.executeProgram = function (eventMetaId, programTemplateId, viewProgram) {
                    if (programTemplateId) {
                        if (!$scope._eventDetail.IsSignUpRequired && $scope._eventDetail.CanExecute) {
                            if (hasPlayerSportsInfo()) {
                                //SchedulerService.joinEventForPE($scope);
                                $scope.$broadcast('eventIdForProgramExecute', eventMetaId, false, $scope._eventDetail);
                            }
                            else {
                                if (confirm("You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". Do you want to create a new sport profile and sign up for this event?")) {
                                    //SchedulerService.joinEventForPE($scope, true);
                                    $scope.$broadcast('eventIdForProgramExecute', eventMetaId, false, $scope._eventDetail);
                                }
                            }
                            setTimeout(function () {
                                if (viewProgram && viewProgram == "ViewProgram") {
                                    $('#InPlayerSideHide').hide();
                                }
                            }, 1000);

                        }
                        else {
                            $('#radOnlyEvent').modal('hide');
                            $scope.$broadcast('eventIdForProgramExecute', eventMetaId, false, $scope._eventDetail);

                            setTimeout(function () {
                                if (viewProgram && viewProgram == "ViewProgram") {
                                    $('#InPlayerSideHide').hide();
                                }
                            }, 1000);
                        }
                    }
                    else {
                        alert("Program template not linked in this event.");
                    }
                };


                //  Hitter Handicap
                $scope.hitterAndHandicapEvent = function (eventId, eventTitle, startDate, FeeAmount, IsSingUpRequred) {
                    $scope.$broadcast('openHitterHandicapPagePlayer', { EventMetaId: eventId, Title: eventTitle, TryoutData: startDate, FeeAmount: FeeAmount, IsSingUpRequred: IsSingUpRequred });
                };

                //Survey
                $scope._openSurveyForm = function (surveyId, eventMetaId, eventTitle, isSkipFlage) {

                    $scope.$broadcast('OpenSurveyForm',
                        {
                            SurveyId: surveyId,
                            EventMetaId: eventMetaId,
                            EventTitle: eventTitle,
                            IsReadOnly: false,
                            IsSurveySkipped: isSkipFlage
                        }, callBackFunction);
                };

                SchedulerService.commonServices($scope);
            }

        }]);

})(angular.module('PlayerModuleSPA'));
