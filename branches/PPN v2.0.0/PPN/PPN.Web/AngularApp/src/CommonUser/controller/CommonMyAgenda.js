(function (module) {
    module.controller('MyAgendaCtrl', ['$scope', '$compile', 'API', 'SchedulerService', '$location', '$timeout', 'alertService',
        function ($scope, $compile, API, SchedulerService, $location, $timeout, alertService) {
            var _orgId = 0;
            if (localStorage['_OrgId'] !== undefined) {
                _orgId = localStorage['_OrgId'];
            }
            $scope.isCoach = localStorage._UserType == "Coach" ? true : false;
            //scheduler Function
            $scope._filterParamObj = {
                filterBypersonal: null,
                filterBySingupRequired: null,
                filterByPaid: null,
                eventStatusId: null,
                eventTypeId: null,
                seasonTeamId: null,
            };

            $scope.dummyOrgLogoURLForReadOnly = '/Content/images/dummy-org-img.jpg';

            //custom view here
            //var customMyAgenda = kendo.ui.AgendaView.extend({
            //    endDate: function () {
            //        return kendo.date.addDays(kendo.ui.AgendaView.fn.endDate.call(this), 23);
            //    }
            //});

            if (localStorage._UserType == 'Coach') {
                $scope.isCoach = true;
                $scope.checkedAll = {};
            }
            var customMyAgenda = SchedulerService.customAgendaMonthlyView();
            $scope.showHideEventType = true;
            var callApiBySearchEventTitle = false;
            var recurrenceRuleAdd = null;
            var unSubscribeFlage = false;
            var filterByCondition = {
                arrayView: [{ type: customMyAgenda, title: "My-Agenda" }],
                eventFilter: false,
                defaultEventtypeVal: 0,
                moduleName: "PerformanceCenter"
            };
            $scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();
            $scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);
            //$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();
            $scope.coachDataSource = SchedulerService.getCoachDataSource();
            $scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);
            $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);
            $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'MyAgenda');
            $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

            SchedulerService.getLookupsForPlayer($scope);
            SchedulerService.commonServices($scope);

            // Get all the required lookups for coach - new design pattern
            SchedulerService.getLookupsForCoach($scope);
            //add scheduler sections
            $scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
            $scope._signUpRequired = {
                EventMetaId: '',
                SignedUp: null,
                AttendingFlag: null
            };
            $scope.filterInvities = false;
            $scope.addProgramTypeCode = function (eventTypeId) {
                if (eventTypeId != null && $scope.eventTypeDataSource1) {
                    var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", eventTypeId, "LookUpName");
                    $scope.showHideProgramType = false;
                    $scope.tournamentFlag = false;
                    if (lookUpName === "program") {
                        $scope.showHideProgramType = true;
                    }
                    else if (lookUpName === "tournament") {
                        $scope.tournamentFlag = true;
                    }
                }
            };
            //sEventNote
            $scope.addEventNotes = function (eventMetaId) {
                $scope.EventNoteLits = [];
                $scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
                $("#eventNotes").modal('show');
            };
            $scope.saveEventNote = function () {
                $("#eventNotes").modal('hide');
            };
            //$scope.joinEvent = function (joinType) {
            //    SchedulerService.joinEvent($scope, joinType);
            //}
            //sCancel sign up
            //$scope.cancelEvent = function (joinType) {
            //    SchedulerService.cancelEvent($scope, joinType);
            //};

            //sCancel sign up
            $scope.cancelEvent = function (joinType, eventMetaId) {
                SchedulerService.cancelEvent($scope, joinType, 0, eventMetaId);
            };

            $scope.cancelEventForUser = function (joinType, userId) {
                SchedulerService.cancelEvent($scope, joinType, userId);
                setTimeout(function () {
                    global.overlayFix('.k-widget.k-window.k-state-focused');
                }, 500);
            };

            //All Series sign up 
            $scope.allSeriesSignup = function (joinType) {
                SchedulerService.allSeriesSignup($scope, joinType);
            };

            //$scope.showWhoAreSigning = function () {
            //    SchedulerService.getWhoAreSigningList($scope);
            //    //get the maxm z-index of the respective div or elm
            //    var index = parseInt(global.findHighestZIndex('.popupSlide'));
            //    $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
            //    $('.modal-content.second-popup').css({ 'z-index': index + 3 });
            //};
            //$scope.showWhoAreAttending = function (isAllInvities) {
            //    if (isAllInvities == undefined || isAllInvities == false) {
            //        isAllInvities = false;
            //        $('#checkBoxForAllAttending').attr('checked', false);
            //    }
            //    SchedulerService.getWhoAreAttending($scope, isAllInvities);
            //};

            //$scope.onAttendanceCheckAllHandle = function () {
            //    angular.forEach($scope.PlayerAttancceList.EventAttendance, function (obj, key) {
            //        obj.AttendanceFlag = $scope._checkedAll;
            //    });
            //}

            $scope.onAttendanceCheckAllHandle = function (isTrueFalse) {
                if (isTrueFalse) {
                    angular.forEach($scope.PlayerAttancceList.EventAttendance, function (item, key) {
                        item.AttendanceFlag = true;
                        $("#checkbox" + (key + 1)).prop('checked', true);
                    });
                }
                else {
                    angular.forEach($scope.PlayerAttancceList.EventAttendance, function (item, key) {
                        item.AttendanceFlag = false;
                        $("#checkbox" + (key + 1)).prop('checked', false);
                    });
                }
            };
            $scope.tackAttendance = function (eventMetaId) {
                SchedulerService.tackAttendance($scope, eventMetaId);
            };

            $scope.tackAttendance = function (eventMetaId) {
                SchedulerService.tackAttendance($scope, eventMetaId);
            };
            $scope._checkAllDayFlage = function (sDate, eDate) {
                $("#start").val(moment(sDate).format('MM/DD/YYYY h:mm A'));
                $("#start").trigger('change');
                //alert($("#start").val())
                $("#enddate").val(moment(eDate).format('MM/DD/YYYY h:mm A'));
                $("#enddate").trigger('change');
            };
            $scope.onCreateIndividualEventChange = function (val) {
                SchedulerService.onCreateIndividualEventChange($scope, val);
            };
            $scope.handleCreateIndividualCheckbox = function (val) {
                SchedulerService.handleCreateIndividualCheckbox($scope, val);
            };
            $scope.privateEvent = function (privateState) {
                SchedulerService.getIsPrivateEvent(privateState);
                if (privateState) {
                    $("#privateEvent").parent().addClass("isPrivate");
                    $("#privateEvent").parent().removeClass("isPublic");
                }
                else {
                    $("#privateEvent").val(false);
                    $("#privateEvent").parent().removeClass("isPrivate");
                    $("#privateEvent").parent().addClass("isPublic");
                }
            };
            $scope.publicEvent = function () {
                $("#organizationEvent").data("kendoMobileSwitch").enable(true);
                $("#teamEventId").data("kendoMobileSwitch").enable(true);
                $("#allPlayerInvitees").data("kendoMobileSwitch").enable(true);
            };

            //event image uploader
            SchedulerService.eventImageForCoach($scope);

            SchedulerService.getScriptFunction();

            SchedulerService.commonServices($scope);

            //$scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
            //    var programTypeId = 0;
            //    if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined") {
            //        var programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId")
            //        $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);
            //    }
            //}
            $scope.checkImportanceLevel = function (e) {
                var val = '';
                e = e || event;
                var cb = e.srcElement || e.target;
                if (cb.type !== 'checkbox') { return true; }
                var cbxs = document.getElementById('radiocb').getElementsByTagName('input'), i = cbxs.length;
                while (i--) {
                    if (cbxs[i].type && cbxs[i].type == 'checkbox' && cbxs[i].id !== cb.id) {
                        cbxs[i].checked = false;
                    }
                }
                $scope.importanceLevelVal = $('#radiocb :checked').val();
                SchedulerService.getAddImportanceClass(val);
            };
            $scope.addRepeat = function () {
                $("#addRepeatModel").modal('show');
            };
            $scope.$watch(
                function ($scope) {
                    var bool = false;
                    if ($scope.PlayerAttancceList != undefined) {
                        for (var i = 0; i < $scope.PlayerAttancceList.EventAttendance.length; i++) {
                            if (!$scope.PlayerAttancceList.EventAttendance[i].AttendanceFlag) {
                                bool = false;
                                break;
                            }
                            else {
                                bool = true;
                            }
                        }
                    }
                    return bool;
                },
                function (newValue) {
                    $scope._checkedAll = newValue;
                });
            $scope.gotoGameRoster = function (id, rId, seasonTeamId, teamRosterStatus) {
                //closing the previously opened scheduler slider
                if (global.openedSliderQue.length > 0) {
                    global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                }
                if (id == 0) {
                    id = rId;
                }
                if (!seasonTeamId) {
                    alert('Please assign a team for this event.');
                }
                else if (teamRosterStatus !== 'A') {
                    //alert('Team roster is not aprroved yet! Please approve it first.');
                    var seasonTeamName = "";
                    if ($scope.TeamDataSource1) {
                        seasonTeamName = global.getMatchedPropertyByProperty($scope.TeamDataSource1, "SeasonTeamId", seasonTeamId, "SeasonTeamName");
                    }
                    alertService.showDialog("Warning", "Team roster for <b>" + seasonTeamName + "</b> has not been approved or finalized. Team roster/players must be approved to setup a game roster.");
                }
                else {
                    var redirect = baseURL + '/admin-c#/gameroster?eid=' + id + '&sid=' + seasonTeamId;
                    location.assign(redirect);
                    //$location.url(redirect);
                }
            };
            ////add Invitees List by Template
            var clearFunction = function () {
                $scope.inviteeFilter = {
                    Name: '',
                    Type: '',
                    GradYears: [],
                    AgeGroupIds: ($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
                    CurrentSeasonOnly: true,
                    DobStart: '',
                    DobEnd: ''
                };
                $('#graduationYearId').val('');
                $('#playerAndTeamNameId').val('');
            };
            clearFunction();
            $scope.invitessListPush = [];
            var inviteesCount = 0;
            var isSaveinvitees = false;
            $scope.isDateOfBirth = false;
            $scope.addInvitees = function () {
                clearFunction();
                SchedulerService.getAgeLevelDataSource($scope);
                if (inviteesCount == 0) {
                    inviteesCount = inviteesCount + 1;
                    $scope.attendees_kOptions = SchedulerService.getAttendeesDataSource($scope);
                }
                else {
                    $("#inviteesTemplateGrid").data("kendoGrid").dataSource.read();
                }
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
            };
            $scope.searchByInviteesName = function (isDateOfBirth) {
                $scope.isDateOfBirth = isDateOfBirth;
                $("#inviteesTemplateGrid").data("kendoGrid").dataSource.read();
            };
            $scope.selectAllPlayers = function () {
                var len = $scope.inviteestPlayerList.length;
                if ($('#chk_pAll').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        $scope.invitessListPush.push({ ID: $scope.inviteestPlayerList[i].ID, Name: $scope.inviteestPlayerList[i].Name, index: $scope.inviteestPlayerList[i].ID.split(":").join('') });
                        $('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).prop('checked', true);
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {
                        angular.forEach($scope.invitessListPush, function (obj, key) {
                            angular.forEach($scope.inviteestPlayerList, function (dObj, key) {
                                if (obj.ID === dObj.ID) {
                                    var index = global.getMatchedIndexByObject($scope.invitessListPush, 'ID', obj.ID)
                                    if (index >= 0) {
                                        $scope.invitessListPush.splice(index, 1);
                                    }
                                }
                            });
                        });
                        $('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).prop('checked', false);
                        $('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).removeAttr('checked');
                        //$scope.invitessListPush = [];
                    }
                }
            };
            $scope.checkboxChecked = function (item, isTrue) {
                var checkBoxid = item.ID.split(":").join('');
                if (isTrue) {
                    $scope.invitessListPush.push({ ID: item.ID, Name: item.Name, index: checkBoxid });
                }
                else {
                    var index = global.getMatchedIndexByObject($scope.invitessListPush, 'ID', item.ID)
                    if (index >= 0) {
                        $scope.invitessListPush.splice(index, 1);
                    }
                }
            };
            $scope.removeInvitees = function (item) {
                $scope.attendeesIdList = [];
                var index = global.getMatchedIndexByObject($scope.invitessListPush, 'ID', item.ID)
                if (index >= 0) {
                    $scope.invitessListPush.splice(index, 1);
                    $('#invitees' + item.index).prop('checked', false);
                }
                angular.forEach($scope.invitessListPush, function (obj, key) {
                    $scope.attendeesIdList.push(obj.ID)
                });
            };
            $scope.saveAllInvitees = function () {
                //add Invitees data in orginal invitees list here//
                $scope.attendeesIdList = [];
                angular.forEach($scope.invitessListPush, function (obj, key) {
                    $scope.attendeesIdList.push(obj.ID)
                });
                angular.copy($scope.invitessListPush, $scope.orginalInviteesNameList);
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
            };
            $scope.closeInvittesSlider = function () {
                $scope.invitessListPush = [];
                angular.copy($scope.orginalInviteesNameList, $scope.invitessListPush);
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
            };
            $scope.inviteesSettingCompExp = function () {
                global.slideModalMinMax('#inviteesSetting', '.page-header', 'L', { 'z-index': '10080' });
            };
            //end Invitees List by template 
            //Add Template filter by age garoup and Program type
            $scope.AgeGroupId = 0;
            $scope.ProgramTypeCode = 0;
            $scope.txtProgramTemplateSearch = '';
            var countAddFunction = 0;
            $scope.addTemplate = function () {
                $scope.ProgramTypeId = 0;
                $('#txtProgramTemplate').val('');
                $scope.txtProgramTemplateSearch = '';
                SchedulerService.getAgeLevelDataSource($scope);
                $scope.ProgramTypeCode = ($scope.programTypeDataSourceList.length > 0) ? $scope.programTypeDataSourceList[0].ProgramTypeCode : '';
                if (countAddFunction == 0) {
                    countAddFunction = countAddFunction + 1;
                    $scope.programGrid_kOptions = SchedulerService.getProgramTemplateList($scope);
                }
                else {
                    $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
                }
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#templateSetting', '.page-header', 'M', configs);
            };
            //$scope.selectProgramTemplate = function (item) {
            //    var AgeGroupName = '';
            //    if (item.PBTemplateName == "None") {
            //        item.PBTemplateName = '';
            //    }
            //    else {
            //        AgeGroupName = global.getMatchedPropertyById($scope.ageLevelList, $scope.AgeGroupId, 'Value');
            //        AgeGroupName = "(" + AgeGroupName + ")";
            //    };
            //    $scope.programTemplateName = item.PBTemplateName + AgeGroupName
            //    $scope.programTemplateId = item.PBTemplateId;
            //    var configs = {
            //        'z-index': '10080'
            //    };
            //    global.slideModalShow('#templateSetting', '.page-header', 'M', configs);
            //};
            $scope.ProgramTypeCodeChange = function (programTypeCode, ageGroupId) {
                var programTypeId = 0;
                if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined" && programTypeCode != '' && programTypeCode !== '') {
                    programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId");
                }
                $scope.AgeGroupId = ageGroupId;
                $scope.ProgramTypeId = programTypeId;
                if ($scope.ProgramTypeCode != 0 && $scope.AgeGroupId != 0) {
                    $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
                }
            };
            //Survey

            var callBackFunction = function (eventMetaId) {
                SchedulerService.refreshEventDetail($scope._eventDetail.EventMetaId, $scope);
            };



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
            $scope.seartTemplateByText = function (txtVal) {
                $scope.txtProgramTemplateSearch = txtVal;
                $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
            };
            $scope.closeSlide = function () {
                global.slideModalShow('#templateSetting', '.page-header', 'M');
            };
            $scope.templateSettingCompExp = function () {
                global.slideModalMinMax('#templateSetting', '.page-header', 'M');
            };
            $scope.previewProgram = function (pbTemplateId) {
                $scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
            };
            $scope.executeProgram = function (eventMetaId, programTemplateId) {

                if (programTemplateId) {
                    $('#radOnlyEvent').modal('hide');
                    $scope.$broadcast('eventIdForProgramExecute', eventMetaId);
                }
                else {
                    alert("Program template is not linked with this event.");
                }
            };


            //Event Payment
            $scope.payAndSignUpSingle = function (autoSignUpForEvent) {

                var evtPaySlider = function () {
                    $("#radOnlyEvent").modal("hide");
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

            $scope.joinEvent = function (joinType, eventMetaId) {

                if (hasPlayerSportsInfo()) {
                    SchedulerService.joinEvent($scope, joinType, false, eventMetaId);
                }
                else if (confirm("You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". Do you want to create a new sport profile and sign up for this event?")) {
                    SchedulerService.joinEvent($scope, joinType, true, eventMetaId);
                }
            };

            $scope.cancelEvent = function (joinType, eventMetaId) {
                SchedulerService.cancelEvent($scope, joinType, 0, eventMetaId);
            };

            $scope.payAndSignUp = function (autoSignUpForEvent) {

                if ($scope._eventDetail.IsSeriesIndividual === true) {
                    var evtPaySlider = function () {
                        $("#radOnlyEvent").modal("hide");

                        var eventIds = [];
                        //eventIds.push($scope._eventDetail.EventMetaId);
                        for (var i = 0; i < $scope._selectedGroupEvents.length; i++) {
                            eventIds.push($scope._selectedGroupEvents[i].EventMetaId);
                        }

                        $scope.$broadcast('openEventPaymentSlider', {
                            EventMetaIds: eventIds,
                            EventTitle: $scope._eventDetail.EventTitle,
                            // TotalAmount: $scope._groupFeeSummary.AttendeesTotalFee,
                            TotalAmount: ($scope._eventDetail.SingleFeeForGroupEvent == true) ? $scope._eventDetail.CheckOutPrice : $scope._groupFeeSummary.AttendeesTotalFee,
                            StartDate: $scope._eventDetail.StartDate,
                            EndDate: $scope._eventDetail.EndDate,
                            Location: $scope._eventDetail.Location,
                            AutoSignUpForEvent: autoSignUpForEvent,
                            OrganizationLogo: $scope._eventDetail.OrganizationLogo,
                            HideWillPayByCashBtn: ($scope._eventDetail.WillPayByCash === 1 || $scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                            MultipleEvents: true,
                            SingleFeeForGroupEvent: $scope._eventDetail.SingleFeeForGroupEvent
                        });
                    };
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
            //$scope.hitterAndHandicapEvent = function (eventId, eventTitle, startDate, FeeAmount, IsSingUpRequred) {
            //    $scope.$broadcast('openHitterHandicapPage', { EventMetaId: eventId, Title: eventTitle, TryoutData: startDate, FeeAmount: FeeAmount, IsSingUpRequred: IsSingUpRequred });
            //};


            //$scope.PlayerReadOnlyTemplateSliderCloseBtn = function () {
            //    global.slideModalShow('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
            //};

            //$scope.PlayerReadOnlyTemplateSliderCompExp = function () {
            //    global.slideModalMinMax('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
            //};



            //Event Payment
            $scope.payAndSignUpSingle = function (autoSignUpForEvent) {

                var evtPaySlider = function () {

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
                evtPaySlider();
            };

            $scope.payAndSignUp = function (autoSignUpForEvent) {

                if ($scope._eventDetail.IsSeriesIndividual === true) {
                    var evtPaySlider = function () {

                        var eventIds = [];
                        for (var i = 0; i < $scope._selectedGroupEvents.length; i++) {
                            eventIds.push($scope._selectedGroupEvents[i].EventMetaId);
                        }

                        $scope.$broadcast('openEventPaymentSlider', {
                            EventMetaIds: eventIds,
                            EventTitle: $scope._eventDetail.EventTitle,
                            // TotalAmount: $scope._groupFeeSummary.AttendeesTotalFee,
                            TotalAmount: ($scope._eventDetail.SingleFeeForGroupEvent == true) ? $scope._eventDetail.CheckOutPrice : $scope._groupFeeSummary.AttendeesTotalFee,
                            StartDate: $scope._eventDetail.StartDate,
                            EndDate: $scope._eventDetail.EndDate,
                            Location: $scope._eventDetail.Location,
                            AutoSignUpForEvent: autoSignUpForEvent,
                            OrganizationLogo: $scope._eventDetail.OrganizationLogo,
                            //HideWillPayByCashBtn: ($scope._eventDetail.WillPayByCash === 1 || $scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                            HideWillPayByCashBtn: ($scope._eventDetail.EnableCashNCheque !== true) ? 1 : 0,
                            MultipleEvents: true,
                            SingleFeeForGroupEvent: $scope._eventDetail.SingleFeeForGroupEvent
                        });
                    }
                    evtPaySlider();
                }
                else {
                    $scope.payAndSignUpSingle(autoSignUpForEvent);
                }

            };


            //End Program Template 
            //End Scheduler Function

            //Performance Center My Agenda
            /*    $scope._agendaList = [];
                var getMyAgendaList = function () {
                    var params = {
                        filterByStartDate:"02/20/2018",
                        filterByEndDate: "03/23/2018",
                        OrgId: _orgId,
                        UserTimezone: 345,
                        filterByEvaluation: false,
                        filterByEventTypeName: "",
                        IsMyAgenda:true,
                        ProgramType: "",
                        selectedTeam: "",
                        SeasonIds: 130,
                        SportsId:1,
                        UserId:0
                    };
                    API.getWithParams("/Scheduler/GetEventList", params).then(function (data) {
                        $scope._agendaList = data;
                    });
                }
    
               getMyAgendaList();*/

        }]);
})(angular.module('CommonMyAgendaModule', []));
