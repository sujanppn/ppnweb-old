
(function () {


    angular.module('PlayerModuleSPA').controller('MyTeamPlayerCtrl', ['$scope', 'API', '$compile', '$window', 'SchedulerService', '$timeout', 'myTeamListService', 'localStorageService',
        function ($scope, API, $compile, $window, SchedulerService, $timeout, myTeamListService, localStorageService) {


            $window.document.title = "My Team";

            $scope.isOrgValid = true;

            $scope.currentUserId = localStorage._UserId;
            $scope._orgIdFromTeam = 0;

            $scope._selectedSeasonTeamId = 0;
            var dummyImage = baseURL + '/Content/images/dummy-profile-img.png';
            $scope._teamDetails = {};
            $scope._orgCoaches = [];
            $scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };

            var teamList = [];

            $scope.isHideShow = false;
            $scope.notFoundMsz = false;

            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage._UserType == 'Player') {
                if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                    _sportsID = localStorage._SelectedSportsId;
                    $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
                }
            }

            // if parent 
            if (localStorage._UserType) {
                $scope._userType = localStorage._UserType;
            }
            var _selectedChildUserId = 0;
            var _isParent = false;
            if ($scope._userType === "Parent") {
                _isParent = true;
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
            }


            function displayCoach(title) {
                var element = $('#' + title);
                $.get(baseURL + '/Components/Organization/PartialViews/' + title + '.html?d=' + (new Date()).getMilliseconds()).success(function (data) {
                    element.html('');
                    element.append(data);
                    $('.trashed').remove();
                    $compile(element.contents())($scope);
                    $scope.$apply();
                });
            }

            var getTeamDetails = function () {
                var url = "";
                url = '/Profile/GetMyTeamDetails/' + $scope._selectedSeasonTeamId;
                if (_isParent) {
                    url = '/Profile/GetMyTeamDetails/' + $scope._selectedSeasonTeamId + '/' + _selectedChildUserId;
                }
                API.get(url, { ShowLoader: true }).then(function (data) {

                    $scope._teamDetails = data;
                    //   $scope.$apply();
                    setTimeout(function () {
                        $("#imgMyteam-" + localStorage._UserId).attr("src", localStorage._ProfileImage);
                    }, 300);

                    $scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };

                    angular.forEach(data["CoachList"], function (obj, key) {
                        if (obj.CoachTitle == 'HC' || obj.CoachTitle == 'TM' || obj.CoachTitle == 'RC' || obj.CoachTitle == 'SP') {
                            $scope._coaches[obj.CoachTitle] = obj;
                            displayCoach(obj.CoachTitle);
                        }
                        else if (obj.CoachTitle == 'AC') {
                            $scope._coaches[obj.CoachTitle].push(obj);
                        }
                    });

                    for (var i = 0; i < $scope._coaches['AC'].length; i++) {
                        displayCoach('AC' + i);
                    }

                    $scope.CoachList = data.CoachList;


                });
                //  $scope.$apply();
                setTimeout(function () {
                    $("#imgMyteam-" + localStorage._UserId).attr("src", localStorage._ProfileImage);
                }, 300);
            }

            $scope._filterParamObj = {
                filterBypersonal: null,
                filterBySingupRequired: null,
                filterByPaid: null,
                eventStatusId: null,
                eventTypeId: null,
                seasonTeamId: null,
            };

            var myTeamList = myTeamListService.data;
            $scope._filterParamObj.seasonTeamId = (myTeamList.length > 0) ? myTeamList[0].SeasonTeamId : '';

            $scope.selectedTeam_kOptions = {
                dataSource: {
                    transport: {
                        read: function (e) {

                            teamList = myTeamList;

                            if (teamList && teamList.length > 0) {
                                $scope._orgIdFromTeam = teamList[0].OrganizationId;
                            }

                            if (teamList.length === 0) {
                                $scope.isOrgValid = false;
                                $scope.isHideShow = false;
                                $scope.notFoundMsz = true;
                                e.success([]);
                            } else {
                                $scope.isHideShow = true;
                                $scope.notFoundMsz = false;
                                e.success(teamList);
                            }

                            //API.get('/Profile/GetMyTeams/' + _sportsID, { ShowLoader: true }).then(function (data) {
                            //    if (data !== undefined && data !== null) {
                            //        $scope._filterParamObj.seasonTeamId = (data.length > 0) ? data[0].SeasonTeamId : '';
                            //        teamList = data;

                            //        if (teamList && teamList.length > 0) {
                            //            $scope._orgIdFromTeam = teamList[0].OrganizationId;
                            //        }

                            //        if (data.length === 0) {                                    
                            //            $scope.isOrgValid = false;
                            //            $scope.isHideShow = false;
                            //            $scope.notFoundMsz = true;
                            //        } else {
                            //            $scope.isHideShow = true;
                            //            $scope.notFoundMsz = false;
                            //            e.success(data);
                            //        }

                            //    } else {
                            //        $scope.isHideShow = false;
                            //        $scope.notFoundMsz = true;
                            //    }
                            //});
                        }
                    }
                },
                dataTextField: "SeasonTeamName",
                dataValueField: "SeasonTeamId",
                headerTemplate: '<div class="dropdown-header"></div>',
                valueTemplate: function (dataItem) {
                    if (dataItem === undefined || dataItem.SeasonTeamName === "") {
                        return "";
                    }
                    else {
                        var img = (dataItem.RosterPhoto !== '') ? dataItem.RosterPhoto : dummyImage;
                        var template = '<img class="selected-value" src="' + img + '" alt="" /><span>{{dataItem.SeasonTeamName}}</span>';
                        return template;
                    }
                },
                template: function (dataItem) {
                    var template = '';
                    var img = (dataItem.RosterPhoto !== '') ? dataItem.RosterPhoto : dummyImage;
                    template = '<div class="tracker-select clearfix"><span class="k-state-default tracker-tauko">' +
                            '<img src="' + img + '" alt="" /></span>' +
                            '<span class="k-state-default tracker-jiu"><h3>{{dataItem.SeasonTeamName}}</h3></span></div>';
                    return template;
                }
            };

            $scope.onSeasonTeamChange = function () {
                if ($scope._selectedSeasonTeamId !== 0 && $scope.isOrgValid) {
                    $scope._filterParamObj.seasonTeamId = $scope._selectedSeasonTeamId;
                    $scope._orgIdFromTeam = global.getMatchedPropertyByProperty(teamList, "SeasonTeamId", $scope._selectedSeasonTeamId, "OrganizationId");
                    getTeamDetails();
                    try {
                        $scope.scheduler.dataSource.read();
                    } catch (e) {
                    }
                }
            };

            $scope._saveMyTeamInfo = function () {
                var jerseyNo = $scope._teamDetails.TeamDetails.JerseyNumber;
                if (jerseyNo === null || jerseyNo === 0) {
                    jerseyNo = '';
                }

                var model = {
                    SeasonTeamId: $scope._teamDetails.TeamDetails.SeasonTeamId,
                    MemberType: 'player',
                    JerseyNumber: jerseyNo
                };
                var isValid = true;
                if (isValid) {
                    API.post('/Profile/UpdateMyTeamInfo', JSON.stringify(model)).then(function (data) {
                        console.log(data);
                        for (var i = 0; i < $scope._teamDetails.TeamPlayers.length; i++) {
                            if ($scope._teamDetails.TeamPlayers[i].UserId == $scope.currentUserId) {
                                $scope._teamDetails.TeamPlayers[i].JerseyNumber = jerseyNo;
                                global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
                                $('#SetJerseyNumber.popupSlide').removeAttr('size');
                            }
                        }
                    });
                }
            }

            /*----------------------------------Agenda Calendar--------------------------------------------*/
            var currentTime = new Date();
            var month = currentTime.getMonth();
            var day = currentTime.getDate();
            var year = currentTime.getFullYear();
            var currentFullDate = new Date(year, month, day, '08', '00');
            var newEndDate = moment(currentFullDate.toString()).format('MM/DD/YYYY h:mm A');

            var _orgId = 0;
            //if (localStorage['_OrgId'] !== undefined) {
            //    _orgId = localStorage['_OrgId'];
            //}
            var isMobNTab = window.global.isTabOrMobile;
            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            else {
                $scope.isTabNMob = false;
            }


            var callApiBySearchEventTitle = false;
            var recurrenceRuleAdd = null;
            var unSubscribeFlage = false;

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
                moduleName: "PlayerMyTeam",

            };
            $scope._signUpRequired = {
                EventMetaId: '',
                SignedUp: null,
                AttendingFlag: null
            };
            $scope.showHideEventType = true;
            $scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);


            //    $scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

            $scope.coachDataSource = SchedulerService.getCoachDataSource();

            $scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);

            $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

            $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'MyTeam');

            $scope.ageLevelDataSource = SchedulerService.getAgeLevelDataSource($scope);

            $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

            $scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
                var programTypeId = 0;
                if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined") {
                    var programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId")
                    $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);
                }
            }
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
                    if (lookUpName === "program") {
                        $scope.showHideProgramType = true;
                    }
                    else {
                        $scope.showHideProgramType = false;
                    };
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

            
            $scope.joinEvent = function (joinType, eventMetaId) {

                if (hasPlayerSportsInfo()) {
                    SchedulerService.joinEvent($scope, joinType, false, eventMetaId);
                }
                else if (confirm("You haven't setup sport profile for \"" + $scope._eventDetail.SportsName + "\". Do you want to create a new sport profile and sign up for this event?")) {
                    SchedulerService.joinEvent($scope, joinType, true, eventMetaId);
                }
            }
            //sCancel sign up
            $scope.cancelEvent = function (joinType, eventMetaId) {
                SchedulerService.cancelEvent($scope, joinType, 0, eventMetaId);
            };
            //All Series sign up 
            $scope.allSeriesSignup = function (joinType) {

                SchedulerService.allSeriesSignup($scope, joinType);
            };

            $scope.showWhoAreSigning = function () {
                SchedulerService.getWhoAreSigningList($scope);
                //get the maxm z-index of the respective div or elm
                var index = parseInt(global.findHighestZIndex('.popupSlide'));
                $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
                $('.modal-content.second-popup').css({ 'z-index': index + 3 });
            };

            $scope.showWhoAreAttending = function (isAllInvities) {
                if (isAllInvities == undefined || isAllInvities == false) {
                    isAllInvities = false;
                    $('#checkBoxForAllAttending').attr('checked', false);
                }
                SchedulerService.getWhoAreAttending($scope, isAllInvities);
            };

            $scope.onAttendanceCheckAllHandle = function () {
                angular.forEach($scope.PlayerAttancceList.EventAttendance, function (obj, key) {
                    obj.AttendanceFlag = $scope._checkedAll;
                });
            }

            $scope.tackAttendance = function (eventMetaId) {
                SchedulerService.tackAttendance($scope, eventMetaId);
            };

            $scope._getStartDate = function (val) {
                $scope.endDate = moment(val.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
                endDateWithOneHourAdd = moment(val.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
                $("#enddate").val($scope.endDate);
                $("#enddate").trigger('change');
            }

            $scope._getEndDate = function (valEndDate, valStartDate, recurrenceRoles) {
                var totalDays = valEndDate - valStartDate;
                var date = moment(valEndDate.toString()).format('MM/DD/YYYY');
                $(".k-recur-until").val(date);
                $(".k-recur-until").change();

            }
            $scope._checkAllDayFlage = function (sDate, eDate) {
                $("#start").val(moment(sDate).format('MM/DD/YYYY h:mm A'));
                $("#start").trigger('change');
                // alert($("#start").val())
                $("#enddate").val(moment(eDate).format('MM/DD/YYYY h:mm A'));
                $("#enddate").trigger('change');
            }

            $scope.onCreateIndividualEventChange = function (val) {
                SchedulerService.onCreateIndividualEventChange($scope, val);
            };

            $scope.handleCreateIndividualCheckbox = function (val) {
                SchedulerService.handleCreateIndividualCheckbox($scope, val);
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

            SchedulerService.getScriptFunction();

            SchedulerService.getLookupsForPlayer($scope);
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


            $scope.addProgramTypeCode = function (eventTypeId) {
                if (eventTypeId != null && $scope.eventTypeDataSource1) {
                    var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", eventTypeId, "LookUpName");
                    if (lookUpName === "program") {
                        $scope.showHideProgramType = true;
                    }
                    else {
                        $scope.showHideProgramType = false;
                    };
                }

            }

            $scope.PublicProfileCloseBtn = function () {
                global.slideModalShow('#PublicProfile', '.page-header');
            }

            $scope.PublicProfileCompExp = function () {
                global.slideModalMinMax('#PublicProfile', '.page-header');

            }

            var expandState = false;

            $(window).resize(function () {
                var winHeight = $(window).height(),
                    winWidth = $(window).width();

                $('.popupSlide').each(function (elem) {
                    if ($(this).find('.expandcompress i.fa').hasClass('fa-expand')) {
                        $(this).css({ 'width': 95 + '%', 'height': winHeight });
                        $(this).find('.popupSlideBody').css({ 'height': winHeight, 'width': 100 + '%' });
                    } else {
                        $(this).css({ 'width': winWidth, 'height': winHeight });
                        $(this).find('.popupSlideBody').css({ 'width': winWidth, 'height': winHeight });
                    }
                });
            });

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

            $scope.mTeamAccor = function () {

                $('.circ-btn i').toggleClass('fa-chevron-circle-down fa-chevron-circle-up');
                $('.mTeam-accor-div').toggleClass('full-detail');
            }
            var callBackFunction = function (eventMetaId) {
                SchedulerService.refreshEventDetail($scope._eventDetail.EventMetaId, $scope);
            };
            $scope.changeOwnJerseyNunber = function (userId) {

                var currentUser = localStorage._UserId;
                if (teamList) {

                    $scope.TeamName = global.getMatchedPropertyByProperty(teamList, "SeasonTeamId", $scope._selectedSeasonTeamId, "SeasonTeamName");
                }

                if (userId == currentUser) {
                    global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
                }

            };



            $scope.SetJerseyNumberCloseBtn = function () {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
                $('#SetJerseyNumber.popupSlide').removeAttr('size');

            };

            $scope.SetJerseyNumberCompExp = function () {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalMinMax('#SetJerseyNumber', '.page-header');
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
            $scope.selectProgramTemplate = function (item) {
                if (item.PBTemplateName == "None") {
                    item.PBTemplateName = '';
                }
                $scope.programTemplateName = item.PBTemplateName;
                $scope.programTemplateId = item.PBTemplateId;
                global.slideModalShow('#templateSetting', '.page-header');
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
                global.slideModalShow('#templateSetting', '.page-header', 'M');
            };
            //End Program Template 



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
            }

            var hasPlayerSportsInfo = function () {
                var bool = false;
                if (localStorage['_PlayerSports']) {
                    var spt = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_PlayerSports']), 'SportsId', $scope._eventDetail.EventSportsId, 'SportsName');
                    if (spt) {
                        bool = true;
                    }
                }
                return bool;
            }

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

        }]);

})();


