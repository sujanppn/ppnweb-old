

(function (module) {

    module.controller('GameSchedulesCtrl', ['$scope', 'API', 'dialogService', '$location', 'SchedulerService', 'ServicesForScheduleDate', '$timeout',
        'lookup_EventTypes', 'alertService',
    function ($scope, API, dialogService, $location, SchedulerService, ServicesForScheduleDate, $timeout, lookup_EventTypes, alertService) {

        document.title = "Game Management";

        var str = window.location.href;
        var n = str.indexOf("eventId");
        if (n != -1) {

            var cDateCalendar = str.indexOf("cData");

            if (cDateCalendar != -1) {

                var path = $location.search();
                var date = path.cData;

                if (date) {

                    ServicesForScheduleDate.setStartDate(date);
                } else {
                    ServicesForScheduleDate.setStartDate('');
                }
            }

        } else {
            ServicesForScheduleDate.setStartDate('');
        }
        
        $scope.eventTypeDataSource1 = lookup_EventTypes.data['Data'];

        var checkDestroyCondition = true;
        var allPlayerFlag;

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        var _seasonId = 0;
        if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
            _seasonId = localStorage['_OrgSeasonId'];
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        var _orgSeasonId = 0;
        if (localStorage._UserType == 'Coach') {
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
                $scope._sportsName = localStorage._OrgSportsName;
            }
            if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
                _orgSeasonId = parseInt(localStorage._OrgSeasonId);
            }
        }
        else if (localStorage._UserType == 'Player') {
            if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                _sportsID = localStorage._SelectedSportsId;
                $scope._sportsName = localStorage._SelectedSportsName;
            }
        }

        $scope.isHistoryTab = false;
        $scope.isProgram = false;
        $scope.selectedAgeLevelId = 0;
        var teamAndPlayerList = [];

        var editEventUID = '';
        var openEventEditDialog = false;
        var defaultEventTypeId = 0;
        $scope._filterParamObj = {
            filterBypersonal: null,
            filterBySingupRequired: null,
            filterByPaid: null,
            eventStatusId: null,
            eventTypeId: null,
            seasonTeamId: null,
        };
        var printObject = {
            SeasonTeamId: 0,
            EventMetaId: 0
        };

        var allPlayerId = _orgId + ":" + "Organization";
        var endDateWithOneHourAdd;
        var editEventDetails = {};

        var isMobNTab = window.global.isTabOrMobile;

        if (isMobNTab) {
            $scope.isTabNMob = true;
        }
        else {
            $scope.isTabNMob = false;
        }


        //Location $scopes used in schedular dropdown
        $scope.location = {};
        $scope.location.ItemLocations = [];
        //end Location $scope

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
            moduleName: "Game"
        };
        $scope._signUpRequired = {
            EventMetaId: '',
            SignedUp: null,
            AttendingFlag: null
        };
        $scope._orgIdroot = _orgId; // for GameStatCtrl
        $scope.checkedAll = {};

        $scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope, 'game');

        $scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();
        $scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);

        //$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

        $scope.coachDataSource = SchedulerService.getCoachDataSource();

        $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

        $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'Game');

        $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

        // Get all the required lookups for coach - new design pattern
        SchedulerService.getLookupsForCoach($scope);

        //event image uploader
		SchedulerService.eventImageForCoach($scope);
		$scope.showHideProgramType = false;
		$scope.tournamentFlag = false;
		$scope.showHideEventType = true;

        //Scheduler section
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
				$scope.tournamentFlag = false;
                $scope.showHideProgramType = false;
				if (lookUpName === "program") {
					$scope.showHideProgramType = true;
				}
				else if (lookUpName === "tournament") {
					$scope.tournamentFlag = true;
				}
			}
        };

        $scope.addEventNotes = function (eventMetaId) {
            //$scope.eventNote = '';
            $scope.EventNoteLits = [];
            $scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
            $("#eventNotes").modal('show');
        };

        $scope.saveEventNote = function () {
            $("#eventNotes").modal('hide');
        };

        $scope.joinEvent = function (joinType) {
            SchedulerService.joinEvent($scope, joinType);
        }
        //sCancel sign up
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
        //    SchedulerService.getInviteeListByStatus($scope);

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
            //  alert($("#start").val())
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
           }, function (newValue) {
               $scope._checkedAll = newValue;
           });

        $scope.setIsAllPlayers = function (val) {
            if (val) {
                allPlayerFlag = val;
            }
            else {
                allPlayerFlag = false;
            }
        };

        var goToRosterPage = function (id, rId, seasonTeamId, teamRosterStatus, homeAwayLabelInUrl) {


            //closing the previously opened scheduler slider
            if (global.openedSliderQue.length > 0) {
                global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
            }

            if (id == 0) {
                id = rId;
            }

            var sportsName = localStorage._OrgSportsName;

            if (sportsName !== 'baseball' && sportsName !== 'soccer' && sportsName !== 'hockey' && sportsName !== 'softball') {
                alert('We are working on it.');
                return;
            }

            if (!seasonTeamId) {
                alert('Please assign a team for this event.');
            }
            else if (teamRosterStatus !== 'A') {
                //alert('Team roster is not aprroved yet! Please approve it first.');
                var seasonTeamName = "";
                if ($scope.TeamDataSource1) {
                    var teamName = global.getMatchedPropertyByProperty($scope.TeamDataSource1, "SeasonTeamId", seasonTeamId, "SeasonTeamName");
                    seasonTeamName = "for <b>" + teamName + "</b> ";
                }
                alertService.showDialog("Warning", "Team roster " + seasonTeamName + "has not been approved or finalized. Team roster/players must be approved to setup a game roster.");
            }
            else {
                var sportsTemplateName = '';
                if ($scope._sportsName == 'soccer' || $scope._sportsName == 'hockey' || $scope._sportsName == 'softball') {
                    sportsTemplateName = $scope._sportsName;
                }

                var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId + '&ReturnUrl=gamemanagement' + "&teamType=" + homeAwayLabelInUrl;
                $location.url(redirect);
            }
        };

        var d = 0;
        var isAllEvent = false;

        $scope.gotoGameRosterFromHistory = function (id, rId, seasonTeamId, teamRosterStatus, startDate) {
            localStorage._grStartDate = moment.utc(startDate, "YYYY-MM-DDThh:mm:00.000Z").format("MM/DD/YYYY");
            goToRosterPage(id, rId, seasonTeamId, teamRosterStatus, $scope._homeAwayLabel);

        };

        //$scope.gotoGameRoster = function (id, rId, seasonTeamId, teamRosterStatus, dataItem) {

        //    isAllEvent = dataItem.isAllDay;

        //    if (dataItem.isAllDay) {

        //        if (d == 0) {
        //            d = 1;
        //            goToRosterPage(id, rId, seasonTeamId, teamRosterStatus);
        //            setTimeout(function () {
        //                d = 0;

        //            }, 500);
        //        } else {

        //            setTimeout(function () {
        //                d = 0;

        //            }, 500);
        //        }
        //    }
            
        //};

        var getTeamsLookup = function () {
            var getMyTeamsUrl = "";
            if (localStorage._UserType == 'Coach' && _orgId) {
                getMyTeamsUrl = "/CoachProfile/GetMyTeams/" + _orgId + "/" + _seasonId;
            }
            else if (localStorage._UserType == 'Player') {
                getMyTeamsUrl = "/Profile/GetMyTeams/" + _sportsID;
            }
            API.get(getMyTeamsUrl).then(function (data) {
                if (data.Data) {
                    $scope.TeamDataSource1 = data.Data;
                }
            });
        }
        getTeamsLookup();

        $scope.gotoGameRoster = function (eid, rId, rosterSeasonTeamId, teamRosterStatus, dataItem, homeAwayLabel, isHistoryTab) {

            //console.log("all:" + JSON.stringify(dataItem));
            var id = 0;
            var seasonTeamId = "";
            $scope._homeAwayLabel = homeAwayLabel;
            if ($scope._homeAwayLabel == "home") {
                id = eid;
                seasonTeamId = rosterSeasonTeamId;
            }
            else {
                id = dataItem.opponentTeamGameRosterId;
                seasonTeamId = dataItem.opponentTeamId;

                if (isHistoryTab) {
                    id = dataItem.OpponentTeamGameRosterId;
                    seasonTeamId = dataItem.OpponentTeamId;
                }
            }

            var startDate = JSON.stringify(dataItem.start);
            localStorage._grStartDate = moment.utc(startDate, "YYYY-MM-DDThh:mm:00.000Z").format("MM/DD/YYYY");
            //closing the previously opened scheduler slider
            if (global.openedSliderQue.length > 0) {
                global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
            }

            if (id == 0) {
                id = rId;
            }

            if ($scope._sportsName !== 'baseball' && $scope._sportsName !== 'soccer' && $scope._sportsName !== 'hockey' && $scope._sportsName !== 'softball') {
                alert('We are working on it.');
                return;
            }

            if (!seasonTeamId) {
                alert('Please assign a team for this event.');
                return;
            }
            else if (teamRosterStatus !== 'A') {
                //alert('Team roster is not aprroved yet! Please approve it first.');
                var seasonTeamName = "";
                if ($scope.TeamDataSource1) {
                    var teamName = global.getMatchedPropertyByProperty($scope.TeamDataSource1, "SeasonTeamId", seasonTeamId, "SeasonTeamName");
                    seasonTeamName = "for <b>" + teamName + "</b> ";
                }
                alertService.showDialog("Warning", "Team roster " + seasonTeamName + "has not been approved or finalized. Team roster/players must be approved to setup a game roster.");
                return;
            }
            else {
                var sportsTemplateName = '';
                if ($scope._sportsName === 'soccer' || $scope._sportsName === 'hockey' || $scope._sportsName === 'softball') {
                    sportsTemplateName = $scope._sportsName;
                }

                //var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId;
                var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId + "&ReturnUrl=gamemanagement" + "&teamType=" + homeAwayLabel;
                $location.url(redirect);
            }
        };

        $scope._homeAwayLabel = "";
        $scope.gotoGameRosterNoAll = function (eid, rId, rosterSeasonTeamId, teamRosterStatus, dataItem, homeAwayLabel, isHistoryTab) {
           // console.log("all:" + JSON.stringify(dataItem));
            var id = 0;
            var seasonTeamId = "";
            $scope._homeAwayLabel = homeAwayLabel;
            if ($scope._homeAwayLabel == "home") {
                id = eid;
                seasonTeamId = rosterSeasonTeamId;
            }
            else {
                id = dataItem.opponentTeamGameRosterId;
                seasonTeamId = dataItem.opponentTeamId;

                if (isHistoryTab) {
                    id = dataItem.OpponentTeamGameRosterId;
                    seasonTeamId = dataItem.OpponentTeamId;
                }
            }

           // alert(seasonTeamId +":" + id);
           // console.log("data :"+ JSON.stringify(dataItem));
            var startDate = JSON.stringify(dataItem.start);
            localStorage._grStartDate = moment.utc(startDate, "YYYY-MM-DDThh:mm:00.000Z").format("MM/DD/YYYY");
          
            if (dataItem.isAllDay) {
                if (d == 0) {
                    d = 1;
                    goToRosterPage(id, rId, seasonTeamId, teamRosterStatus, $scope._homeAwayLabel);
                    setTimeout(function () {
                        d = 0;
                    }, 500);
                } else if (1) {

                    setTimeout(function () {
                        d = 0;

                    }, 500);
                }
            } else {

                if (dataItem.tail && dataItem.head && dataItem.middle && dataItem.tail != true && dataItem.middle != true && dataItem.head != true) {
                    goToRosterPage(id, rId, seasonTeamId, teamRosterStatus, $scope._homeAwayLabel);
                    d = 1;
                    setTimeout(function () {
                        d = 0;
                    }, 500);
                } else if (dataItem.head && dataItem.head == true) {
                    // alert('else if');
                    goToRosterPage(id, rId, seasonTeamId, teamRosterStatus, $scope._homeAwayLabel);
                    d = 1;
                    setTimeout(function () {
                        d = 0;
                    }, 500);
                }
                if (dataItem.tail === undefined && dataItem.head === undefined && dataItem.middle === undefined) {
                    //  alert('last if');
                    goToRosterPage(id, rId, seasonTeamId, teamRosterStatus, $scope._homeAwayLabel);
                    d = 1;
                    setTimeout(function () {
                        d = 0;
                    }, 500);
                }
                var sportsTemplateName = '';
                if ($scope._sportsName === 'soccer' || $scope._sportsName === 'hockey' || $scope._sportsName === 'softball') {
                    sportsTemplateName = $scope._sportsName;
                }
                //var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId;
                var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId + "&ReturnUrl=gamemanagement" + "&teamType=" + homeAwayLabel;
                $location.url(redirect);
            }
        };

        var readAgendaView = function () {

            $scope.scheduler.dataSource.read();
        };


        //$scope.initialVal = 0;

        //if ($scope.initialVal == 0) {

        //    alert($scope.initialVal);

        //    ServicesForScheduleDate.setStartDate('');
        //}

        //PB Template preview
        $scope.previewProgram = function (pbTemplateId) {
            $scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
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

        //Add Template filter by age garoup and Program type
        $scope.AgeGroupId = 0;
        $scope.ProgramTypeCode = 0;
        $scope.txtProgramTemplateSearch = '';
        $scope.programTemplateId = '';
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
        $scope.selectProgramTemplate = function (item) {
            var AgeGroupName = '';
            if (item.PBTemplateName == "None") {
                item.PBTemplateName = '';
            }
            else {
                AgeGroupName = global.getMatchedPropertyById($scope.ageLevelList, $scope.AgeGroupId, 'Value');
                AgeGroupName = "(" + AgeGroupName + ")";
            };

            $scope.programTemplateName = item.PBTemplateName;
            $scope.programTemplateId = item.PBTemplateId;
            global.slideModalShow('#templateSetting', '.page-header', 'M');
        };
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
        //scheduler Event search by different paramiters
        $('#serchResult').hide();
        $('#bakcToscheduler').hide();
        $scope.EventTitleList = [];
        $scope.initialScheduler = '';

        $scope.queryPram = {
            eventTypeName: 'Game'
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

        //end Scheduler sections

        var getMyTeamsUrl = '';
        if (localStorage._UserType == 'Coach' && _orgId && _orgId !== '0') {
            getMyTeamsUrl = "/CoachProfile/GetMyTeams/" + _orgId + "/" + _orgSeasonId;
        }
        else if (localStorage._UserType == 'Player') {
            getMyTeamsUrl = "/Profile/GetMyTeams/" + _sportsID;
        }

        $scope.onEventTypeChange = function (e) {
            if (e.sender.text().trim() === "Program") {
                $scope.isProgram = true;

            } else {
                $scope.isProgram = false;
            }
        };

        $scope.ForTitle = function (Guid, EventMetaId) {
            var url = baseURL + '/Web/JoinEvent?confirm=&guid=' + Guid + '&&iid=' + EventMetaId;
            $scope.UrlTitle = url;
            $(".UrlTitle").css('cursor', 'pointer');
        };

        $scope.gotoEventPublicURL = function (Guid, EventMetaId) {
            var url = baseURL + '/Web/JoinEvent?confirm=&guid=' + Guid + '&&iid=' + EventMetaId;
            var win = window.open(url);
            win.focus();
        };
        var printDialog = 0;

        $scope._homeAwayLabelForPrint = "";
        $scope.printOptions = function (eventMetaId, seasonTeamId, data, homeAwayLabelForPrint) {
            $scope._homeAwayLabelForPrint = homeAwayLabelForPrint;
            //if ($scope._sportsName == 'soccer') {

            //    if (printDialog == 0) {
            //        printDialog = 1;
            //        window.open(baseURL + '/admin-c#/gameRosterSoccerPrintForCoach?eid=' + eventMetaId + '&sid=' + seasonTeamId, '_blank');
            //        setTimeout(function () {
            //            printDialog = 0;
            //        }, 1500);
            //    }
            //    return;
            //}

            printObject.EventMetaId = eventMetaId;
            printObject.SeasonTeamId = seasonTeamId;

            if ($scope._homeAwayLabelForPrint == "away") {
                printObject.EventMetaId = data.opponentTeamGameRosterId;
                printObject.SeasonTeamId = data.opponentTeamId;
            }
           
            $('#printOptionsModal').modal('show');
            //window.open(baseURL + '/admin-c#/gameRosterPrint?eid=' + eventMetaId + '&sid=' + seasonTeamId, '_blank');
        };

        $scope._printGameRoster = function (optionName) {
            if (!printObject.EventMetaId || !printObject.SeasonTeamId) {
                alert('Invalid game event');
                return;
            }

            if ($scope._sportsName == 'soccer') {
                var rosterPrintUrl = optionName === 'gameRosterPrintLineup' ? 'gameRosterSoccerPrintLineup' : 'gameRosterSoccerPrintForCoach';
                window.open(baseURL + '/admin-c#/' + rosterPrintUrl + '?eid=' + printObject.EventMetaId + '&sid=' + printObject.SeasonTeamId, '_blank');
            }
            else if ($scope._sportsName == 'baseball') {
                window.open(baseURL + '/admin-c#/' + optionName + '?eid=' + printObject.EventMetaId + '&sid=' + printObject.SeasonTeamId, '_blank');
            }
            else {
                window.open(baseURL + '/admin-c#/' + optionName + '?eid=' + printObject.EventMetaId + '&sid=' + printObject.SeasonTeamId, '_blank');
            }
        };

        // Game History

        $scope._pastAndCurrentSeasonList = [];

        $scope.filterHistory = {
            SeasonId: 0,
            StartDate: moment().subtract(90, "days").format("MM/DD/YYYY"),
            EndDate: moment().format("MM/DD/YYYY"),
            EventTitle: ''
        };

        var getPastCurrentSeasonList = function () {
            API.get('/Organization/GetOrgSeasonBySeasonState/' + _orgId + '/PAST,CURRENT').then(function (data) {
                if (data && data.Data) {
                    $scope._pastAndCurrentSeasonList = data.Data;
                    $scope.filterHistory.SeasonId = parseInt(_seasonId);
                }
            });
        }; getPastCurrentSeasonList();


        $scope.gameHistoryGridOptions = {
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
                            eventTypeLookUpName: 'game',
                            seasonId: ($scope.filterHistory.SeasonId != '' && $scope.filterHistory.SeasonId != 0) ? $scope.filterHistory.SeasonId : 0,
                            Dir: sortOrder,
                            Field: sortField,
                        }
                        if ($scope.isHistoryTab) {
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
                { field: "EventName", title: "Game Events", width: 100 },
                { field: "Location", title: "Location", width: 100 },
                { field: "StartDate", title: "Start Date", width: 120 },
                //{ field: "Timem", title: "End Date", width: "15%" },
                { field: "", title: "Action", width: 440 }
            ],
            rowTemplate: kendo.template($('#gameHistoryGridRowTemplate').html())
        };

        $scope.getGameHistory = function () {
            $scope.isHistoryTab = true;
            try {
                $scope.gameHistoryGrid.dataSource.read();
            } catch (e) {
                console.log(e);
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
        // Tryout history end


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

        $scope.goToScoreCardDialog = function (dataItem) {
            global.slideModalShow('#ScoreCard', '.page-header');

        }
        $scope.ScoreCardCloseBtn = function () {
            global.slideModalShow('#ScoreCard', '.page-header');
        }

        $scope.ScoreCardCompExp = function () {
            global.slideModalMinMax('#ScoreCard', '.page-header');
        }

        global.sliderResize();


    }]);

})(angular.module('AdminCoachModuleSPA'));