
(function (module) {

    module.controller('ProgramListCtrl', ['$scope', 'API', 'dialogService', '$location', '$window', 'SchedulerService', '$timeout',
        function ($scope, API, dialogService, $location, $window, SchedulerService, $timeout) {

            $window.document.title = "Program Evaluation";
            var isMobNTab = window.global.isTabOrMobile;
            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            else {
                $scope.isTabNMob = false;
            }
         
            $scope.isCoach = false;
            if (localStorage._UserType === 'Coach') {
                $scope.isCoach = true;
                $scope.checkedAll = {};
            }

            var calendarHeight = 300;
            var windowheight = $(window).height();
            if (windowheight > 555) {
                calendarHeight = windowheight - 300;
            };

            $('#createIndicidualEventwrp').hide();

            var emailreg = "^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+$";

            var emailInit = function () {
                $scope.emailreg = emailreg;
            };
            emailInit();

            var allPlayerFlag;
            var helper = {};

            var _orgId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }
            else {
                if (localStorage._UserType === 'Coach') {

                    location.assign(baseURL + '/admin-c#/redirect');
                }
            }

            $scope.programType = false;
            $scope.selectedAgeLevelId = 0;
            var teamAndPlayerList = [];
            var editEventUID = '';
            var openEventEditDialog = false;
            var eventTypeIdValue;
            var EventTypeList = [];

            //var customMyAgenda = kendo.ui.AgendaView.extend({
            //    endDate: function () {
            //        return kendo.date.addDays(kendo.ui.AgendaView.fn.endDate.call(this), 23);
            //    }
            //});

            var customMyAgenda = SchedulerService.customAgendaMonthlyView();

            var filterByCondition = {
                arrayView: [{ type: customMyAgenda, title: "My-Agenda" }],
                eventFilter: false,
                defaultEventtypeVal: 0,
                moduleName: "PROGRAMEVALUATION"
            };

            var getEventType = function () {
                API.get("/EventType/GetEventTypes").then(function (result) {
                    EventTypeList = result['Data'];
                    var data = result['Data'];
                    for (var i = 0; i < data.length; i++) {
                        if (data[i].EventTypeName === "Program") {
                            eventTypeIdValue = data[i].EventTypeId;
                            filterByCondition.defaultEventtypeVal = data[i].EventTypeId;
                        }
                    }
                }, function (data) {
                    e.error([]);
                });

            };
            getEventType();

            $scope._signUpRequired = {
                EventMetaId: '',
                SignedUp: null,
                AttendingFlag: null
            };

            var allPlayerId = _orgId + ":" + "Organization";
            var endDateWithOneHourAdd;
            var editEventDetails = {};

            $scope._filterParamObj = {
                filterBypersonal: null,
                filterBySingupRequired: null,
                filterByPaid: null,
                eventStatusId: null,
                eventTypeId: null,
                seasonTeamId: null,
            };

            //Location $scopes used in schedular dropdown
            $scope.location = {};
            $scope.location.ItemLocations = [];
            //end Location $scope

            $scope.calendarModuleName = "PROGRAMEVALUATION";

            $scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();

            $scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);

            //$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

            $scope.coachDataSource = SchedulerService.getCoachDataSource();

            $scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);

            $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

            $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope);

            $scope.ageLevelDataSource = SchedulerService.getAgeLevelDataSource($scope);

            $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

            // Get all the required lookups for coach - new design pattern
            SchedulerService.getLookupsForCoach($scope);

            //event image uploader
            SchedulerService.eventImageForCoach($scope);

            if (localStorage._UserType == 'Player') {
                SchedulerService.getLookupsForPlayer($scope);
            }

            SchedulerService.commonServices($scope);

            $scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
                var programTypeId = 0;
                if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined") {
                    programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId");
                }
                $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);
            }

            //start scheduler sections
            $scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
            $scope._signUpRequired = {
                EventMetaId: '',
                SignedUp: null,
                AttendingFlag: null
            };
            $scope.filterInvities = false;
            $scope.showHideProgramType = true;

            //sEventNote
            $scope.addEventNotes = function (eventMetaId) {
                $scope.EventNoteLits = [];
                $scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
                $("#eventNotes").modal('show');
            };

            $scope.saveEventNote = function () {
                $("#eventNotes").modal('hide');
            };

            $scope._signUpRequired = {
                EventMetaId: '',
                SignedUp: null,
                AttendingFlag: null
            };
            $scope.joinEvent = function (joinType) {
                SchedulerService.joinEvent($scope, joinType);
            }
            //Cancel sign up
            $scope.cancelEvent = function (joinType) {
                SchedulerService.cancelEvent($scope, joinType);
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
            }

            $scope.tackAttendance = function (eventMetaId) {
                SchedulerService.tackAttendance($scope, eventMetaId);
            };

            $scope.tackAttendance = function (eventMetaId) {
                SchedulerService.tackAttendance($scope, eventMetaId);
            };

            $scope._checkAllDayFlage = function (sDate, eDate) {
                $("#start").val(moment(sDate).format('MM/DD/YYYY h:mm A'));
                $("#start").trigger('change');
                //   alert($("#start").val())
                $("#enddate").val(moment(eDate).format('MM/DD/YYYY h:mm A'));
                $("#enddate").trigger('change');
            }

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

            SchedulerService.getScriptFunction();

            SchedulerService.commonServices($scope);

            //$scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
            //    var programTypeId = 0;
            //    if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined") {
            //        var programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId")
            //        $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);
            //    }
            //}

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
            }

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
            }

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
            }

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


            //Survey
            $scope._openSurveyForm = function (surveyId, eventMetaId, eventTitle) {

                $scope.$broadcast('OpenSurveyForm',
                    {
                        SurveyId: surveyId,
                        EventMetaId: eventMetaId,
                        EventTitle: eventTitle,
                        IsReadOnly: false
                    });
            };


            //Add Template filter by age garoup and Program type
            $scope.AgeGroupId = 0;
            $scope.ProgramTypeCode = 0;
            $scope.txtProgramTemplateSearch = '';
            var countAddFunction = 0;
            $scope.addTemplate = function () {
                $scope.ProgramTypeId = 0;
                $('#txtProgramTemplate').val('');
                $scope.txtProgramTemplateSearch = '';
                $scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
                $scope.ProgramTypeCode = ($scope.programTypeDataSourceList.length > 0) ? $scope.programTypeDataSourceList[0].ProgramTypeCode : '';
                if (countAddFunction == 0) {
                    countAddFunction = countAddFunction + 1;
                    $scope.programGrid_kOptions = SchedulerService.getProgramTemplateList($scope);
                }
                else {
                    $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
                }

                var configs = {
                    'z-index': '10004'
                };
                global.slideModalShow('#templateSetting', '.page-header', 'M', configs);
            };
            //$scope.selectProgramTemplate = function (item) {
            //    if (item.PBTemplateName == "None") {
            //        item.PBTemplateName = '';
            //    }
            //    $scope.programTemplateName = item.PBTemplateName;
            //    $scope.programTemplateId = item.PBTemplateId;
            //    global.slideModalShow('#templateSetting', '.page-header');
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
            }
            $scope.seartTemplateByText = function (txtVal) {
                $scope.txtProgramTemplateSearch = txtVal;
                $("#PBTemplateGrid").data("kendoGrid").dataSource.read();
            };
            $scope.closeSlide = function () {
                global.slideModalShow('#templateSetting', '.page-header', 'M');
            };
            //End Program Template 

            //End Scheduler Function

            $scope.addNewProgram = function () {
                $scope.schedulerOptions.addEvent({
                    ActionType: 'NewAddProgram',
                    Data: {
                        EventTypeId: eventTypeIdValue || 0
                    }
                })
            }

            // Program execute
            //$scope.executeProgram = function (eventDetail) {
            //    var eventMetaId=eventDetail.eventMetaId;
            //    if (eventMetaId) {
            //        $('#radOnlyEvent').modal('hide');
            //        $scope.$broadcast('eventIdForProgramExecute', eventMetaId);
            //    } 
            //    //else {
            //    //    alert("Program template is not linked with this event.");
            //    //}
            //};

            //PB Template preview
            $scope.previewProgram = function (pbTemplateId) {
                $scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
            };

            $scope.onEventTypeChange = function (e) {
                if (e.sender.text().trim() === "Program") {
                    $scope.programType = true;
                } else {
                    $scope.programType = false;
                }
            };

            var getTeamAndPlayerList = function () {
                API.get("/Scheduler/GetTeamsAndPlayers/" + _orgId).then(function (data) {
                    teamAndPlayerList = data;
                });
            };

            //getTeamAndPlayerList();

            $scope.ForTitle = function (Guid, EventMetaId) {
                var url = baseURL + '/Web/JoinEvent?confirm=&guid=' + Guid + '&&iid=' + EventMetaId;
                $scope.UrlTitle = url;
                $(".UrlTitle").css('cursor', 'pointer');
            };

            $scope.setIsAllPlayers = function (val) {
                if (val) {
                    allPlayerFlag = val;
                }
                else {
                    allPlayerFlag = false;
                }
            };

            $scope._expandSelect = function () {
                $('.multiselect-initial-wrapper').toggleClass('multiselect-control');
            };

            var scrolltop = 0;
            $scope._checkHeight = function () {
                if ($('.multiselect-initial').height() > 80) {

                    $('.multiSelectExpand').css({ 'display': 'block' });

                    setTimeout(function () {
                        $('.multiselect-initial-wrapper').animate({ scrollTop: scrolltop }, 'slow', function () {
                            scrolltop = scrolltop + 20;
                        });
                    }, 2000);
                }
                else {
                    $('.multiSelectExpand').css({ 'display': 'none' });
                }
            };
            // Program execute
            $scope.executeProgram = function (eventMetaId, programTemplateId) {
                if (eventMetaId && programTemplateId && programTemplateId != '0') {
                    $('#radOnlyEvent').modal('hide');
                    var showAllInvitees = $scope._eventDetail.IsSignUpRequired === true ? false : true;
                    $scope.$broadcast('eventIdForProgramExecute', eventMetaId, showAllInvitees);
                }
                else {
                    alert("Program template is not linked with this event.");
                }
            };

            $(document).on('click', '#templateSettingCompExp', function () {
                var configs = {
                    'z-index': '10008'
                };
                $timeout(function () {
                    global.slideModalMinMax('#templateSetting', '.page-header', 'L', configs);
                }, 100);
            });

            $(document).on("click", "#clickTabEventInformation", function (e) {
                $(".thisTabs").hide();
                $(".TabEventInformation").show();
                $('.currents').removeClass('currents');
                $(this).addClass('currents');
            });
            $(document).on("click", "#clickTabInvitees", function (e) {
                $(".thisTabs").hide();
                $(".TabInvitees").show();
                $('.currents').removeClass('currents');
                $(this).addClass('currents');
            });

        }]);

})(angular.module("ProgramEvaluationModule", []));