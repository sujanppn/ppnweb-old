
(function (module) {
    var calendarHeight = 300;
    var windowheight = $(window).height();
    if (windowheight > 555) {
        calendarHeight = windowheight - 300;
    };

    module.controller('TryoutCtrl', ['$scope', 'API', 'dialogService', '$location', '$window', 'SchedulerService', '$route', 'ServicesForScheduleDate', '$timeout', '$rootScope', 'sharedEventDataService',
        function ($scope, API, dialogService, $location, $window, SchedulerService, $route, ServicesForScheduleDate, $timeout, $rootScope, sharedEventDataService) {

            $window.document.title = "Tryouts & Evaluations";
            var isMobNTab = window.global.isTabOrMobile;
            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            else {
                $scope.isTabNMob = false;
            }

            $('#createIndicidualEventwrp').hide();

            var emailreg = "^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+$";

            var emailInit = function () {
                $scope.emailreg = emailreg;
            }; emailInit();

            $scope.callFirst = 0;

            var allPlayerFlag;
            var helper = {};
            $scope.checkedAll = {};
            $scope.isCheckAttendanceTrueFlag = false;

            $scope.validate = function (event) {
                event.preventDefault();
                if ($scope.validator.validate()) {
                    $scope.validationMessage = "Hooray! Your tickets has been booked!";
                    $scope.validationClass = "valid";
                } else {
                    $scope.validationMessage = "Oops! There is invalid data in the form.";
                    $scope.validationClass = "invalid";
                }
            }

            var _orgId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }
            var _seasonId = 0;
            if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
                _seasonId = localStorage['_OrgSeasonId'];
            }

            $scope.isTryoutHistory = false;

            $scope.programType = false;
            $scope.selectedAgeLevelId = 0;
            var teamAndPlayerList = [];

            var editEventUID = '';
            var openEventEditDialog = false;
            var eventTypeIdValue;

            var EventTypeList = [];

            var getEeventType = function () {
                API.get("/EventType/GetEventTypes").then(function (result) {
                    EventTypeList = result['Data'];
                    var data = result['Data'];
                    for (var i = 0; i < data.length; i++) {
                        if (data[i].EventTypeName === "Program") {
                            eventTypeIdValue = data[i].EventTypeId;
                        }
                    }
                }, function (data) {
                    e.error([]);
                });

            };
            getEeventType();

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


            $scope.isViewClicked = false;
            $scope.atFirstTime = true;
            var registrantStat = 0;
            var evaluationStat = 0;

            var schedularDateInit = function () {
                var pathInit = $location.search();
                if (pathInit) {
                    ServicesForScheduleDate.setStartDate(pathInit.td);
                }
            }; schedularDateInit();


            //var initOverlay = function () {               
            //    $('.slider-overlay').css({ 'display': 'none' });
            //    $('body').removeClass("affix");
            //}; initOverlay();

            var initLoadAndCall = function () {

                var path = $location.search();

                if (Object.keys(path).length > 0) {

                    if ($scope.atFirstTime == true) {


                        if (path.orp == 'regp' && path.oep == 'evp') {
                            setTimeout(function () {
                                $scope.$broadcast('openRegistrantPage', { EventMetaId: path.eid, Title: path.et, TryoutDate: path.td });
                                registrantStat = 1;
                                $scope.atFirstTime = false;
                                $scope.isViewClicked = true;

                                setTimeout(function () {

                                    $scope.$broadcast('openEvaluationPage', { EventMetaId: path.eid, Title: path.et, TryoutDate: path.td, IsCheckAttendanceFlag: $scope.isCheckAttendanceTrueFlag });
                                    evaluationStat = 1;
                                }, 600);

                            }, 800);

                        } else if (path.orp == 'regp') {
                            setTimeout(function () {
                                $scope.$broadcast('openRegistrantPage', { EventMetaId: path.eid, Title: path.et, TryoutDate: path.td });
                                registrantStat = 1;
                                $scope.atFirstTime = false;
                                $scope.isViewClicked = true;
                            }, 1000);
                        }
                    }

                    else {

                        if (typeof path.tnPly == 'undefined') {
                            if (path.orp == 'regp' && path.oep == 'evp') {

                                if (evaluationStat == 0) {
                                    $scope.$broadcast('openEvaluationPage', { EventMetaId: path.eid, Title: path.et, TryoutDate: path.td, IsCheckAttendanceFlag: $scope.isCheckAttendanceTrueFlag });
                                    evaluationStat = 1;
                                }

                            } else if (path.orp == 'regp' && path.oep != 'evp' && typeof path.oep == 'undefined') {

                                if (registrantStat == 0) {

                                    $scope.$broadcast('openRegistrantPage', { EventMetaId: path.eid, Title: path.et, TryoutDate: path.td });
                                    registrantStat = 1;
                                }
                                else {
                                    $scope.$broadcast('closeEvaluationPage', {});
                                    evaluationStat = 0;
                                }
                            }
                        } else if (typeof path.tnPly != 'undefined' && path.tnPly != '') {

                            if (evaluationStat == 0) {
                                $scope.$broadcast('openEvaluationPage', { EventMetaId: path.eid, Title: path.et, TryoutDate: path.td, IsCheckAttendanceFlag: $scope.isCheckAttendanceTrueFlag });
                                evaluationStat = 1;
                            }

                        }

                    }

                }
                else {
                    if (registrantStat == 1) {
                        $scope.$broadcast('closeRegistrantPage', {});
                        registrantStat = 0;

                        $scope.isViewClicked = false;
                        $scope.atFirstTime = true;
                        //initOverlay();
                    }

                    if (evaluationStat == 1) {
                        $scope.$broadcast('closeEvaluationPage', {});
                        evaluationStat = 0;

                    }
                }

            }; initLoadAndCall();


            //$scope.openAttendenceContractOfferSlider = function (tryoutId, isCheckAttendanceTrue) {
            //    $scope.$broadcast('openAttendenceContractOfferSlider', { TryOutId: tryoutId, IsCheckAttendanceFlag: isCheckAttendanceTrue });
            //};

            $scope.reloadRegistrantGridFromParent = function () {
                $scope.$broadcast('reloadRegistrantGridFromParent', {});
            };

            window.onhashchange = function (e) {
                initLoadAndCall();
            };

            //var customMyAgenda = kendo.ui.AgendaView.extend({
            //    endDate: function () {
            //        return kendo.date.addDays(kendo.ui.AgendaView.fn.endDate.call(this), 23);
            //    }
            //});

            var customMyAgenda = SchedulerService.customAgendaMonthlyView();

            var filterByCondition = {
                arrayView: [{ type: customMyAgenda, title: "My-Agenda" }],
                eventFilter: false,
                defaultEventtypeVal: 5,
                moduleName: "TryOut"
            };

            //Location $scopes used in schedular dropdown
            $scope.location = {};
            $scope.location.ItemLocations = [];
            //end Location $scope

            $scope.calendarModuleName = "TRYOUT";

            $scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();

            $scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);

            //$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

            $scope.coachDataSource = SchedulerService.getCoachDataSource();

            $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

            $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'TRYOUT');

            $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

            // Get all the required lookups for coach - new design pattern
            SchedulerService.getLookupsForCoach($scope);

            //event image uploader
            SchedulerService.eventImageForCoach($scope);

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

            //All Series sign up 
            $scope.allSeriesSignup = function (joinType) {

                SchedulerService.allSeriesSignup($scope, joinType);
            };
            
            $scope.tackAttendance = function (eventMetaId) {
                SchedulerService.tackAttendance($scope, eventMetaId);
            };

            $scope._checkAllDayFlage = function (sDate, eDate) {
                $("#start").val(moment(sDate).format('MM/DD/YYYY h:mm A'));
                $("#start").trigger('change');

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


            //Add Template filter by age garoup and Program type
            $scope.AgeGroupId = 0;
            $scope.ProgramTypeCode = 0;
            $scope.txtProgramTemplateSearch = '';
            $scope.programTemplateId = '';
            var countAddFunction = 0;
            $scope.addTemplate = function () {
                $('#txtProgramTemplate').val('');
                $scope.txtProgramTemplateSearch = '';
                $scope.ProgramTypeId = 0;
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
            //    var configs = {
            //        'z-index': '10080'
            //    };
            //    $scope.programTemplateName = item.PBTemplateName;
            //    $scope.programTemplateId = item.PBTemplateId;
            //    global.slideModalShow('#templateSetting', '.page-header', configs);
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
                var configs = {
                    'z-index': '10080'
                };
                global.slideModalShow('#templateSetting', '.page-header', 'M', configs);
            };


            //End Program Template 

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

            //scheduler Event search by different paramiters
            $('#serchResult').hide();
            $('#bakcToscheduler').hide();
            $scope.EventTitleList = [];
            $scope.initialScheduler = '';

            $scope.queryPram = {
                programTypeName: 'Tryout'
            }
            $scope.eventTitleSerach = function () {
                $scope.callApiBySearchEventTitle = true;
                SchedulerService.getEventListFilterByEventTitle($scope);
            };

            $scope.backToScheduler = function () {
                $scope.initialScheduler = '';
                $scope.callApiBySearchEventTitle = false;
                $('#defaultSceduler').show();
                $('#bakcToscheduler').hide();
                $('#serchResult').hide();
                $('#eventRecordNotFound').hide();
                $scope.scheduler.dataSource.read();
            };

            //End scheduler Event search by different paramiters

            //End Scheduler Function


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

            $scope.gotoEventPublicURL = function (Guid, EventMetaId) {
                var url = baseURL + '/Web/JoinEvent?confirm=&guid=' + Guid + '&&iid=' + EventMetaId;
                var win = window.open(url);
                win.focus();
                // location.assign(baseURL + '/Web/JoinEvent?confirm=&guid='+Guid+'&&id=' + EventMetaId);
            };

            $scope.setIsAllPlayers = function (val) {
                if (val) { allPlayerFlag = val; }
                else { allPlayerFlag = false; }
            };

            $scope.gotoRegistrantList = function (id, rId, title, evtDetail) {
                if (!id) {
                    id = rId;
                }

                //shared event detail service
                if (evtDetail) {
                    sharedEventDataService.resetData();
                    sharedEventDataService.setData(evtDetail);
                }

                $scope.isViewClicked = true;
                $scope.atFirstTime = false;
                var tryoutData = ServicesForScheduleDate.getStartDate();
                var registrant = 'regp'
                var redirect = '/evaluation/' + '?orp=' + registrant + '&eid=' + id + '&et=' + title + '&td=' + tryoutData;
                $location.url(redirect);

            }

            $rootScope.rs_SwitchToTryoutView = function (params) {
                $scope.gotoRegistrantList(params.EventMetaId, params.RecurrenceId, params.EventTitle);
            };

            //tryout event view
            $scope.goToTryoutViewPage = function (eventId, eventTitle, startDate) {

                $scope.gotoRegistrantList(eventId, eventId, eventTitle);
            };

            // Tryout History

            $scope._pastAndCurrentSeasonList = [];
            $scope.filterHistory = {
                SeasonId: 0,
                StartDate: moment().subtract(90, "days").format("MM/DD/YYYY"),
                EndDate: moment().format("MM/DD/YYYY"),
                EventTitle: ''
            };

            var getPastSeasonList = function () {
                API.get('/Organization/GetCurrentPastOrgSeason/' + _orgId).then(function (data) {

                    if (data && data.Data) {
                        $scope._pastAndCurrentSeasonList = data.Data;
                        $scope.filterHistory.SeasonId = parseInt(_seasonId);
                        $scope.searchTryoutHistory();
                    }
                });
            };

            $scope.funHistoryTab = function () {
                $scope.isTryoutHistory = true;
                getPastSeasonList();

            };



            $scope.tryoutHistoryGridOptions = {
                dataSource: {
                    transport: {
                        read: function (e) {

                            var sortOrder = "desc";
                            var sortField = "StartDate"

                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                sortField = e.data.sort[0].field;
                                sortOrder = e.data.sort[0].dir;
                            }

                            var params = {
                                FromDate: $scope.filterHistory.StartDate, //moment().subtract(1, 'year').format('ddd MMM DD YYYY') + ' 00:00:00',
                                ToDate: $scope.filterHistory.EndDate, //moment().format('ddd MMM DD YYYY') + ' 00:00:00',
                                OrganizationId: _orgId,
                                UserTimezone: global.userTimezoneOffset,
                                searchText: $scope.filterHistory.searchText,
                                isSurvey: false,
                                eventTypeLookUpName: 'program',
                                programType: 'TRYOUT,EVALUATION',
                                seasonId: $scope.filterHistory.SeasonId,
                                Dir: sortOrder,
                                Field: sortField,
                            }

                            if ($scope.isTryoutHistory) {
                                API.getWithParams('/report/EventListByFilter', params, { ShowLoader: true }).then(function (data) {
                                    e.success(data.Data);
                                });
                            } else {
                                e.success([]);
                            }
                        }
                    },
                    serverPaging: false,
                    serverSorting: true
                },
                pageable: false,
                sortable: true,
                groupable: false,
                columns: [
                    { field: "EventName", title: "Tryout Events", width: 250 },
                     { field: "SeasonName", title: "Season", width: 100 },
                    { field: "Location", title: "Location", width: 200 },
                    { field: "StartDate", title: "Start Date", width: 180 },
                    { field: "EndDate", title: "End Date", width: 180 },
                    { field: "", title: "Action", width: 180 }
                ],
                rowTemplate: kendo.template($('#tryoutHistoryGridRowTemplate').html())
            };

            $scope.searchTryoutHistory = function () {
                var seasonId = $scope.filterHistory.SeasonId;

                var season = global.getMatchedPropertyByProperty($scope._pastAndCurrentSeasonList, 'SeasonId', seasonId, null);
                if (season && season.SeasonStartDate) {
                    //$scope.filterHistory.StartDate = moment.utc(season.SeasonStartDate).format('ddd MMM DD YYYY') + ' 00:00:00';
                }
                if (season && season.SeasonEndDate) {
                    //$scope.filterHistory.EndDate = moment.utc(new Date()).format('ddd MMM DD YYYY') + ' 00:00:00';                  
                }

                $scope.tryoutHistoryGrid.dataSource.read();
            };

            // Tryout history end

            //PB Template preview
            $scope.previewProgram = function (pbTemplateId) {
                $scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
            };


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


            // Tab events
            $scope._expandSelect = function () {
                $('.multiselect-initial-wrapper').toggleClass('multiselect-control');
            };
            $scope.expTemplateSettingSlider = function () {
                global.slideModalMinMax('#templateSetting', '.page-header');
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


            $scope.isCloseReg = 0;

            $(".clickhereTabScheduled").click(function () {
                $(".comTab").hide();
                $(".clickhereTabScheduledcont").show();
                $('.current').removeClass('current');
                $(this).addClass('current');
            });

            $(".clickhereTabHistory").click(function () {
                $(".comTab").hide();
                $(".clickhereTabHistorycont").show();
                $('.current').removeClass('current');
                $(this).addClass('current');
            });

            // Program execute
            $scope.executeProgram = function (eventMetaId, programTemplateId) {
                if (programTemplateId) {
                    $('#radOnlyEvent').modal('hide');
                    var showAllInvitees = $scope._eventDetail.IsSignUpRequired === true ? false : true;
                    $scope.$broadcast('eventIdForProgramExecute', eventMetaId, showAllInvitees);
                }
                else {
                    alert("Program template is not linked with this event.");
                }
            };
          

        }]);

})(angular.module("AdminCoachModuleSPA"));