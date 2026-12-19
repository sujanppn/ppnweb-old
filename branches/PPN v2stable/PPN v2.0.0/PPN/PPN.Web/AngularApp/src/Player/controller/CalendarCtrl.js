
(function (module) {

    module.controller('CalendarCtrl', ['$scope', 'API', 'dialogService', '$window', 'SchedulerService', '$timeout', 'localStorageService',
    function ($scope, API, dialogService, $window, SchedulerService, $timeout, localStorageService) {

        var timezoneOffset = new Date().getTimezoneOffset() * (-1);
        userTimezone = timezoneOffset.toString();

        $scope.dummyOrgLogoURL = '/Content/assets/images/ppn/logo-invert.png';
        $scope.dummyOrgLogoURLForReadOnly = '/Content/images/dummy-org-img.jpg';

        var searchCount = 0;
        var editEventBySearchEventTitle = false;
        var callApiBySearchEventTitle = false;

        $window.document.title = "Calendar";

        var isMobNTab = window.global.isTabOrMobile;

        if (isMobNTab) {
            $scope.isTabNMob = true;
        }
        else {
            $scope.isTabNMob = false;
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
            _sportsID = localStorage._SelectedSportsId;
            $scope._sportsName = localStorage._SelectedSportsName;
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

        var cStartDate,
            cEndDate,
            cLocation,
            cEventTypeId,
            cTitle,
            addNewEvent = true;
        checButtonClick = true;
        checkDestroyCondition = false;
        recurrenceExceptionLength = 0;

        var allPlayerFlag;

        $scope._eventDetail = {};
        $scope.isProgramExecuteEnabled = false;

        $("#featureClick").click(function (e) {
            e.preventDefault();
        });

        $scope.featureNotAvailable = function () {
            alert("Feature is not available !");
        };

        var spliceString = function (string, index, numToDelete, char) {
            return string.substr(0, index) + char + string.substr(index + numToDelete);
        };

        $scope.validate = function (event) {
            event.preventDefault();
            if ($scope.validator.validate()) {
                $scope.validationMessage = "Hooray! Your tickets has been booked!";
                $scope.validationClass = "valid";
            } else {
                $scope.validationMessage = "Oops! There is invalid data in the form.";
                $scope.validationClass = "invalid";
            }
        };
        // MM/DD/YYYY h:mm a
        var todayDay = moment((new Date()).toString()).format('MM/DD/YYYY');

        // var dt = moment("08:15 AM", ["h:mm A"]).format("HH:mm A");
        // Return today's date and time
        var currentTime = new Date();
        // returns the month (from 0 to 11)
        var month = currentTime.getMonth();
        // returns the day of the month (from 1 to 31)
        var day = currentTime.getDate();
        // returns the year (four digits)
        var year = currentTime.getFullYear();
        var currentFullDate = new Date(year, month, day, '08', '00');
        var newEndDate = moment(currentFullDate.toString()).format('MM/DD/YYYY h:mm A');
        var _orgId = 0;
        if (localStorage['_OrgId'] !== undefined) {
            _orgId = localStorage['_OrgId'];
        }
        $scope.programType = false;
        $scope.selectedAgeLevelId = 0;


        $scope.toolbarOptions = {
            items: [
                { type: "button", text: "New Event" }
            ]
        };

        var editEventUID = '';
        var openEventEditDialog = false;
        var eventTypeIdValue;
        var getEeventType = function () {
            API.get("/EventType/GetEventTypes").then(function (result) {

                var data = result["Data"];
                for (var i = 0; i < data.length; i++) {
                    if (data[i].EventTypeName === "Program") {
                        eventTypeIdValue = data[i].EventTypeId;
                    }
                }
            }, function (data) {
                e.error([]);
            });

        };
        //getEeventType();

        var allPlayerId = _orgId + ":" + "Organization";
        var endDateWithOneHourAdd;
        var editEventDetails = {};

        var getMyTeamsUrl =  "/Profile/GetMyTeams/" + _sportsID;

        $scope.TeamDataSource = new kendo.data.DataSource({
            transport: {
                read: function (e) {
                    API.get(getMyTeamsUrl).then(function (data) {
                        if (data.length === 0) {
                            $scope.teamHideShow = true;
                            $scope.teamAvailable = "Team not available !";
                        }
                        e.success(data);
                    }, function (data) {
                        e.error([]);
                    });
                }
            }
        });

        $scope.seasonTeam_kMultiOptions = {
            serverFiltering: false,
            transport: {
                read: function (e) {
                    API.get(getMyTeamsUrl).then(function (data) {
                        if (data.length === 0) {
                            $scope.teamHideShow = true;
                            $scope.teamAvailable = "Team not available !";
                        }
                        $scope.TeamDataSource1 = data;
                        e.success(data);
                    }, function (data) {
                        e.error([]);
                    });
                }
            }
        };

        $scope.attendeesDataSource = new kendo.data.DataSource({
            transport: {
                read: function (e) {
                    API.get("/Scheduler/GetTeamsAndPlayers/" + _orgId).then(function (data) {
                        e.success(data);
                    }, function (data) {
                        e.error([]);
                    });
                }
            }
        });

        $scope.coachDataSource = new kendo.data.DataSource({
            transport: {
                read: function (e) {
                    API.get("/Scheduler/GetCoaches?orgId=" + _orgId + "&seasonId=" + _seasonId).then(function (data) {

                        if (data && data['Data']) {
                            e.success(data['Data']);
                        } else {
                            e.success([]);
                        }

                    }, function (data) {
                        //e.error([]);
                        e.success([]);
                    });
                }
            }
        });

        $scope.eventTypeDataSource = {
            dataSource: {
                transport: {
                    read: function (e) {
                        API.get("/EventType/GetEventTypes").then(function (data) {
                            //var forNone = {
                            //    EventTypeId: 0,
                            //    EventTypeName: "None",
                            //    color: "transparent"
                            //};
                            //data.unshift(forNone);
                            e.success(data["Data"]);
                            $scope.eventTypeDataSource1 = data["Data"];

                        });
                    }
                }
            },
            headerTemplate: '<div class="dropdown-header"></div>',
            valueTemplate: function (dataItem) {
                if (dataItem === undefined || dataItem.SeasonTeamName === "") {
                    return "";
                }
                else {

                    var template = '<span class="k-scheduler-mark round-dot" style="background-color:' + dataItem.color + '"></span><span class="dot-name">{{dataItem.EventTypeName}}</span>';
                    return template;
                }
            },
            template: function (dataItem) {
                var template = '';
                template = '<div class="tracker-select my-team-ko-wrapper clearfix"><span class="k-state-default tracker-tauko my-team-ko-tauko clearfix">' +
                        '<span class="k-scheduler-mark pull-left" style="background-color:' + dataItem.color + ';margin-top:10px;"></span>' +
                        '<span class="k-state-default tracker-jiu pull-left"><h3>{{dataItem.EventTypeName}}</h3></span></div>';
                return template;
            }
        };

        $scope.programTypeDataSource = new kendo.data.DataSource({
            transport: {
                read: function (e) {
                    API.get("/Scheduler/GetProgramTypeLookUp").then(function (data) {
                        e.success(data);
                    }, function (data) {
                        e.error([]);
                    });
                }
            }
        });

        $scope.ageLevelDataSource = new kendo.data.DataSource({
            optionLabel: "",
            transport: {
                read: function (e) {
                    API.get('/CommonLookup/GetGeneralLookupJSON/AGEGROUP').then(function (data) {
                        e.success(data['AGEGROUP']);
                    }, function (data) {
                        e.error([]);
                    });
                }
            }
        });

        $scope.eventStatusDataSource = new kendo.data.DataSource({
            transport: {
                read: function (e) {
                    API.get("/Scheduler/GetEventStatus").then(function (data) {

                        if (data && data["Data"]) {
                            e.success(data["Data"]);
                        } else {
                            e.success([]);
                        }

                    }, function (data) {
                        e.error([]);
                    });
                }


            }
        });


        $scope.onEventTypeChange = function (e) {
            if (e.sender.text().trim() === "Program") {
                $scope.programType = true;

            } else {
                $scope.programType = false;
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

        $scope.onAgeLevelChange = function (ageLevelId) {
            $scope.selectedAgeLevelId = ageLevelId;
            $scope.programTemplateDataSource.read();
        };

        $scope.options = {
            format: "#",
        }

        $scope.setIsAllPlayers = function (val) {
            if (val) {
                allPlayerFlag = val;
            }
            else {
                allPlayerFlag = false;
            }

        };

        $scope._filterParamObj = {
            filterBypersonal: null,
            filterBySingupRequired: null,
            filterByPaid: null,
            eventStatusId: null,
            eventTypeId: null,
            seasonTeamId: null,
            seasonTeamIds: [],
            SignedupEventOnly: null
        };

        var EditableTemplate = ($("#customEditorTemplate").html());

        var testSundar = {
            template: kendo.template($("#customEditorTemplate").html())
        };

        var CustomAgenda = kendo.ui.AgendaView.extend({
            endDate: function () {
                var date = kendo.ui.AgendaView.fn.endDate.call(this);
                return kendo.date.addDays(date, 2);
            }
        });

        $scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
            var programTypeId = 0;
            if ($scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length > 0) {

                programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId");
            }
            $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);

        };

        var deleteID = 0;
        var hasRecurrenceException = false;
        var recurrenceRuleAdd = null;
        var unSubscribeFlage = false;

        var recurrenceRuleAdd = null;
        var unSubscribeFlage = false;

        var customMyAgenda = SchedulerService.customAgendaMonthlyView();

        var filterByCondition = {
            arrayView: [
                { type: "day" },
                { type: "week" },
                { type: "month", selected: true, },
                { type: customMyAgenda, title: "Agenda" }
            ],
            eventFilter: true,
            defaultEventtypeVal: 0,
            moduleName: "Scheduler"
        };


        $scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();

        //$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

        $scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);

        $scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

        $scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'Scheduler');

        $scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

        SchedulerService.getLookupsForPlayer($scope);
        SchedulerService.commonServices($scope);

        var callBackFunction = function () {
            SchedulerService.refreshEventDetail($scope._eventDetail.EventMetaId, $scope);
        };


        $scope.showHideEventType = true;
        //sEventNote
        $scope.addEventNotes = function (eventMetaId) {
            $scope.EventNoteLits = [];
            $scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
            $("#eventNotes").modal('show');
            //get the maxm z-index of the respective div or elm
            var index = parseInt(global.findHighestZIndex('.popupSlide'));
            $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
            $('.modal-content.second-popup').css({ 'z-index': index + 3 });
        };

        $scope.saveEventNote = function () {
            $("#eventNotes").modal('hide');
        };
        //sEnd Event Note

        $scope.ProgramTypeCodeChange = function (programTypeCode, AgeGroupId) {
            var programTypeId = 0;
            if (typeof $scope.programTypeDataSourceList !== 'undefined' && $scope.programTypeDataSourceList.length !== "undefined") {

                programTypeId = global.getMatchedPropertyByProperty($scope.programTypeDataSourceList, "ProgramTypeCode", programTypeCode, "ProgramTypeId");
            }
            $scope.programTemplateDataSource = SchedulerService.getProgramTemplate(programTypeId, AgeGroupId);

        }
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

        $scope.addEventNotes = function (eventMetaId) {
            $scope.eventNote = '';
            $scope.EventNoteLits = [];
            if (eventMetaId > 0 && eventMetaId != '') {
                API.get("/Scheduler/GetEventNoteList/" + eventMetaId + "/" + global.userTimezoneOffset).then(function (data) {
                    if (data && data['Data']) {
                        $scope.EventNoteLits = data['Data'];
                    }

                });
            }
            $("#eventNotes").modal('show');

            //get the maxm z-index of the respective div or elm
            var index = parseInt(global.findHighestZIndex('.popupSlide'));
            $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
            $('.modal-content.second-popup').css({ 'z-index': index + 3 });
        };
        $scope.saveEventNote = function () {
            $("#eventNotes").modal('hide');
            //$scope._eventNote.EventMetaId = $scope._signUpRequired.EventMetaId;
            //API.get("/Scheduler/SaveEventNote/", JSON.stringify($scope._eventNote)).then(function (data) {
            //    $("#eventNotes").modal('hide');
            //});
        };

        $scope.addRepeat = function () {
            $("#addRepeatModel").modal('show');
        };
        $scope.showHideProgramType = false;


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

        $scope.getfilterListName = [];

        //if (searchCount != 0) {
        var getDataSource = function () {
            $scope.scheduler.dataSource.read();
        }

        $scope.$watch(
        function ($scope) {
            searchCount = 1;
            return $scope._filterParamObj.filterBypersonal;
        },
        function (newValue) {
            if (newValue) {
                $scope.getfilterListName.push({ Value: 'Personal Event', filterType: 'PerSonalEvent', color: null });
                filterByPersonalEvent = true;
                $scope.scheduler.dataSource.read();
            }
            else {
                $scope._filterParamObj.filterBypersonal = null;
                var index = global.getMatchedIndexByObject($scope.getfilterListName, 'Value', 'Personal Event')
                if (index >= 0) {
                    $scope.getfilterListName.splice(index, 1);
                    $scope.scheduler.dataSource.read();
                }

            }
        }
    );
        //sFilter by Sign up Required 
        $scope.$watch(
            function ($scope) {
                return $scope._filterParamObj.filterBySingupRequired;
            },
            function (newValue) {
                if (newValue) {
                    $scope.getfilterListName.push({ Value: 'SignUp Required', filterType: 'SingupREquired', color: null });
                    $scope.scheduler.dataSource.read();
                }
                else {
                    $scope._filterParamObj.filterBySingupRequired = null;
                    var index = global.getMatchedIndexByObject($scope.getfilterListName, 'Value', 'SignUp Required');
                    if (index >= 0) {
                        $scope.getfilterListName.splice(index, 1);
                        $scope.scheduler.dataSource.read();
                    }

                }
            }
        );
        //sFilter by Paid
        $scope.$watch(
            function ($scope) {
                return $scope._filterParamObj.filterByPaid;
            },
            function (newValue) {
                if (newValue) {
                    $scope.getfilterListName.push({ Value: 'Paid', filterType: 'Paid', color: null });

                    $scope.scheduler.dataSource.read();
                }

                else {
                    $scope._filterParamObj.filterByPaid = null;
                    var index = global.getMatchedIndexByObject($scope.getfilterListName, 'Value', 'Paid')
                    if (index >= 0) {
                        $scope.getfilterListName.splice(index, 1);
                        $scope.scheduler.dataSource.read();
                    }

                }
            }
        );

        //sFilter by Status

        $scope.$watch(
            function ($scope) {
                return $scope._filterParamObj.eventStatusId;
            },
            function (newValue) {
                if (newValue) {
                    var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', 'EventStatus')
                    if (index >= 0) {
                        $scope.getfilterListName.splice(index, 1);
                    }
                    if (newValue != 0) {
                        var getValueByEventId = getMatchedValueById($scope.eventStatusDataSource._pristineData, "EventStatusName", "EventStatusId", newValue)
                        $scope.getfilterListName.unshift({ Value: 'Event Status:' + getValueByEventId, EventStatusId: newValue, filterType: 'EventStatus', color: null });
                        $scope.scheduler.dataSource.read();
                    }

                }
            }
        );

        //sFilter by event type
        $scope.$watch(
            function ($scope) {
                return $scope._filterParamObj.eventTypeId;
            },
            function (newValue) {

                if (newValue) {
                    var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', 'EventType')
                    if (index >= 0) {
                        $scope.getfilterListName.splice(index, 1);
                    }
                    var getValueByEventId = getMatchedValueById($scope.eventTypeDataSource1, "EventTypeName", "EventTypeId", newValue)

                    var getColorCodeByEventId = getMatchedValueById($scope.eventTypeDataSource1, "color", "EventTypeId", newValue)
                    $scope.getfilterListName.unshift({ Value: 'Event Type:' + getValueByEventId, EventTypeId: newValue, filterType: 'EventType', color: getColorCodeByEventId });
                    $scope.scheduler.dataSource.read();
                }
            }
        );

        //sFilter by SeasonTeamId
        //$scope.$watch(
        //    function ($scope) {
        //        return $scope._filterParamObj.seasonTeamId;
        //    },
        //    function (newValue) {
        //        if (newValue) {
        //            var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', 'SeasonTeam')
        //            if (index >= 0) {
        //                $scope.getfilterListName.splice(index, 1);
        //            }
        //            var getValueByEventId = getMatchedValueById($scope.TeamDataSource._pristineData, "SeasonTeamName", "SeasonTeamId", newValue)
        //            $scope.getfilterListName.unshift({ Value: 'Teams:' + getValueByEventId, SeasonTeamId: newValue, filterType: "SeasonTeam", color: null });
        //            $scope.scheduler.dataSource.read();
        //        }
        //    }
        //);

        //sFilter by SignedupEventOnly
        $scope.$watch(
            function ($scope) {
                return $scope._filterParamObj.filterBySignedupEventOnly;
            },
            function (newValue) {
                if (newValue) {
                    $scope.getfilterListName.push({ Value: 'Signed up event only', filterType: 'SignedupEventOnly', color: null });
                    getDataSource();
                }
                else {
                    $scope._filterParamObj.filterBySignedupEventOnly = null;
                    var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', 'SignedupEventOnly')
                    if (index >= 0) {
                        $scope.getfilterListName.splice(index, 1);
                        getDataSource();
                    }
                }
            }
        );

        //filter by season team ids
        var oldSeasonTeamFilter = [];
        var isSeasonteamFirstLoad = true;
        //change made to prevent double api call when seasonTeam is first time-filter -2018-may-9 -sunil-manish
        localStorage.lastSeasonTeamIds = $scope._filterParamObj.seasonTeamIds;
        $scope.onSeasonteamFilterChange = function () {
            //To prevent auto change infirst data bind in Teams 
            if (isSeasonteamFirstLoad) {
                isSeasonteamFirstLoad = false;
                return;
            }
            if (localStorage.lastSeasonTeamIds && localStorage.lastSeasonTeamIds == $scope._filterParamObj.seasonTeamIds)
                return;
            localStorage.lastSeasonTeamIds = $scope._filterParamObj.seasonTeamIds;

            $scope._filterParamObj.seasonTeamIds = $scope._filterParamObj.seasonTeamIds ? $scope._filterParamObj.seasonTeamIds : [];
            oldSeasonTeamFilter = oldSeasonTeamFilter ? oldSeasonTeamFilter : [];

            //add case
            if ($scope._filterParamObj.seasonTeamIds.length > oldSeasonTeamFilter.length) {

                for (var i = 0; i < $scope._filterParamObj.seasonTeamIds.length; i++) {
                    if (oldSeasonTeamFilter.indexOf($scope._filterParamObj.seasonTeamIds[i]) < 0) {
                        $scope.getfilterListName.unshift({
                            Value: 'Team: ' + getMatchedValueById($scope.TeamDataSource1, "SeasonTeamName", "SeasonTeamId", $scope._filterParamObj.seasonTeamIds[i]),
                            SeasonTeamId: $scope._filterParamObj.seasonTeamIds[i],
                            filterType: "SeasonTeam",
                            color: null
                        });
                        break;
                    }
                }

            }
            //remove case
            else if (oldSeasonTeamFilter.length > $scope._filterParamObj.seasonTeamIds.length) {
                for (var i = 0; i < oldSeasonTeamFilter.length; i++) {
                    if ($scope._filterParamObj.seasonTeamIds.indexOf(oldSeasonTeamFilter[i]) < 0) {
                        var index = global.getMatchedIndexByObject($scope.getfilterListName, 'SeasonTeamId', oldSeasonTeamFilter[i])
                        if (index > -1) {
                            $scope.getfilterListName.splice(index, 1);
                        }
                        break;
                    }
                }
            }

            oldSeasonTeamFilter = angular.copy($scope._filterParamObj.seasonTeamIds, oldSeasonTeamFilter);
            getDataSource();
        };

        $scope.removeFilterList = function (item) {

            if (item.filterType == "PerSonalEvent") {
                $scope._filterParamObj.filterBypersonal = null;
            }
            else if (item.filterType == "SingupREquired") {
                $scope._filterParamObj.filterBySingupRequired = null;
            }
            else if (item.filterType == "Paid") {
                $scope._filterParamObj.filterByPaid = null;
            }
            else if (item.filterType == "EventStatus") {
                $scope._filterParamObj.eventStatusId = null;
            }
            else if (item.filterType == "EventType") {
                $scope._filterParamObj.eventTypeId = null;
            }
            else if (item.filterType == "SeasonTeam") {
                //$scope._filterParamObj.seasonTeamId = null;
                var idx = $scope._filterParamObj.seasonTeamIds.indexOf(item.SeasonTeamId);
                if (idx >= 0) {
                    $scope._filterParamObj.seasonTeamIds.splice(idx, 1);
                    try {
                        var multiselect = $("#seasonTeamFilter").data("kendoMultiSelect");
                        multiselect.value($scope._filterParamObj.seasonTeamIds);
                        multiselect.trigger("change");
                    } catch (e) {
                        console.log(e);
                    }

                    $scope.onSeasonteamFilterChange();
                }
            }
            else if (item.filterType == "SignedupEventOnly") {
                $scope._filterParamObj.filterBySignedupEventOnly = null;
            }

            if (item.filterType !== "SeasonTeam") {
                var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', item.filterType);

                if (index >= 0) {
                    $scope.getfilterListName.splice(index, 1);
                    $scope.scheduler.dataSource.read();
                }
            }
        };

        //sGet value by id
        var getMatchedValueById = function (arr, valueName, idName, id) {
            var obj = $.grep(arr, function (o) {
                return o[idName] == id;
            });
            if (obj != null && obj.length > 0) { return obj[0][valueName]; }
            else { return null; }

        };

        //sEnd Filter data by different parameters

        var hasPlayerSportsInfo = function () {
            var bool = false;
            if (localStorage._UserType === "Parent") {
                if (localStorage['_SportsList']) {
                    var spt = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_SportsList']), 'SportsId', $scope._eventDetail.EventSportsId, 'SportsName');
                    if (spt) {
                        bool = true;
                    }
                }
            } else {
                if (localStorage['_PlayerSports']) {
                    var spt = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_PlayerSports']), 'SportsId', $scope._eventDetail.EventSportsId, 'SportsName');
                    if (spt) {
                        bool = true;
                    }
                }
            }
            return bool;
        };

        //sSigup attendance and view attendanc list

        $scope._signUpRequired = {
            EventMetaId: '',
            SignedUp: null,
            AttendingFlag: null
        };

        $scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';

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
        $scope.filterInvities = false;
        $scope.showWhoAreAttending = function () {
            API.get("/Scheduler/GetEventAttendanceList/" + $scope._signUpRequired.EventMetaId + "?" + "includeAllInvitees=" + $scope.filterInvities).then(function (data) {
                $scope.PlayerAttancceList = data;
                $scope.baseURL = apiBaseURL;
                $('#attendaceViewModel').modal('show');
            });
        };


        $scope._getStartDate = function (val) {
            $scope.endDate = moment(val.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
            endDateWithOneHourAdd = moment(val.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
            $("#enddate").val($scope.endDate);
            $("#enddate").change();

        };

        //sEnd Take Attendance
        $scope._getEndDate = function (valEndDate) {
            var date = moment(valEndDate.toString()).format('MM/DD/YYYY');
            //$("#signUpDueDate").val(date);
            //$("#signUpDueDate").change();
            $(".k-recur-until").val(date);
            $(".k-recur-until").change();
        };

        $scope.onCreateIndividualEventChange = function (val) {
            SchedulerService.onCreateIndividualEventChange($scope, val);
        };

        $scope.handleCreateIndividualCheckbox = function (val) {
            SchedulerService.handleCreateIndividualCheckbox($scope, val);
        };
        //end sSign up attendance and view attendance list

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
                            // create sport profile
                            $scope.$broadcast('eventIdForProgramExecute', eventMetaId, false, $scope._eventDetail);
                        }
                    }
                }
                else {
                    $('#radOnlyEvent').modal('hide');
                    $scope.$broadcast('eventIdForProgramExecute', eventMetaId, false, $scope._eventDetail);

                    $timeout(function () {
                        if (viewProgram && viewProgram == "ViewProgram") {
                            $('#InPlayerSideHide').hide();
                        }
                    }, 100);
                }
            }
            else {
                alert("Program template not linked in this event.");
            }
        };



        //PB Template preview
        $scope.previewProgram = function (pbTemplateId) {
          
            $scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
        };

        //Survey
        $scope._openSurveyForm = function (surveyId, eventMetaId, eventTitle, isSkipedFlag) {

            //if (_isParent) {
            //    $scope.$broadcast('ViewSurveyReportParent', { SurveyId: surveyId, EventMetaId: eventMetaId, EventTitle: eventTitle });
            //}
            //else {
            //    $scope.$broadcast('OpenSurveyForm',
            //  {
            //      SurveyId: surveyId,
            //      EventMetaId: eventMetaId,
            //      EventTitle: eventTitle,
            //      IsReadOnly: false,
            //      IsSurveySkipped: isSkipedFlag
            //  }, callBackFunction);
            //}


            $scope.$broadcast('OpenSurveyForm',
          {
              SurveyId: surveyId,
              EventMetaId: eventMetaId,
              EventTitle: eventTitle,
              IsReadOnly: false,
              IsSurveySkipped: isSkipedFlag
          }, callBackFunction);


        };



        //sKendo scheduler search by different paramiters
        $('#serchResult').hide();
        $('#bakcToscheduler').hide();
        $scope.EventTitleList = [];
        $scope.initialScheduler = '';
        var GetEvenTitleList = function () {

            var params = {
                txtSearchName: $scope.txtSearch,
                UserTimeZone: global.userTimezoneOffset,
                organizationId: 0,
                seasonId: 0
            };

            if (_isParent) {
                params.UserId = _selectedChildUserId;
            }

            API.getWithParams("/Scheduler/GetEventTitleList", params).then(function (data) {

                if (data && data['Data']) {
                    $scope.EventTitleList = data['Data'];
                }

                $scope.initialScheduler = "true";
                $('#palyerDefaultScheduler').hide();
                $('#bakcToscheduler').show();
                $('#serchResult').show();
            });
        };
        $scope.eventTitleSerach = function () {
            callApiBySearchEventTitle = true;
            GetEvenTitleList();
        };

        $scope.backToScheduler = function () {
            $scope.initialScheduler = '';
            $('#palyerDefaultScheduler').show();
            $('#bakcToscheduler').hide();
            $('#serchResult').hide();
            $('#eventRecordNotFound').hide();
            $scope.scheduler.dataSource.read();
        };

        $scope.privateEvent = function (privateState) {
            if (privateState) {
                $("#privateEvent").parent().removeClass("isPublic");
                $("#privateEvent").parent().addClass("isPrivate");
            }
            else {
                $("#privateEvent").parent().removeClass("isPrivate");
                $("#privateEvent").parent().addClass("isPublic");
            }

        };

        //sEvent Subscribe 
        var GetEventUnSubscribeList = function () {
            API.get("/Scheduler/GetUnSubscribeEventList/" + global.userTimezoneOffset).then(function (data) {
                $scope.EventUnSubscribeList = data;
            });
        };
        $scope.EventUnSubscribeList = function () {
            GetEventUnSubscribeList();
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

            var configs = {
                'z-index': '10080'
            };
            global.slideModalShow('#templateSetting', '.page-header', 'M', configs);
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

        $(document).on('click', '#templateSettingCompExp', function () {
            var configs = {
                'z-index': '10080'
            };
            setTimeout(function () {
                global.slideModalMinMax('#templateSetting', '.page-header', 'M', configs);
            }, 100);
        });


        //End Program Template 

        $(document).on("click", "#newEvent", function () {
            $scope.sschedulerOption.addEvent({});
        });

        $(".clickhereTabScheduled").click(function () {
            $(".thisTab").hide();
            $(".clickhereTabScheduledcont").show();
            $('.current').removeClass('current');
            $(this).addClass('current');
        });

        $(".clickhereTabHistory").click(function () {
            $(".thisTab").hide();
            $(".clickhereTabHistorycont").show();
            $('.current').removeClass('current');
            $(this).addClass('current');
        });
        $(document).ready(function (e) {
            $('#createIndicidualEventwrp').hide();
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
        $(document).on("click", "#clickTabDescription", function (e) {
            $(".thisTabs").hide();
            $(".TabDescription").show();
            $('.currents').removeClass('currents');
            $(this).addClass('currents');
        });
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

        $(document).on('click', 'label.btn.btn-default.low-imp', function () {

            $(this).removeClass('active');
        });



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

        $scope.payAndSignUp = function (autoSignUpForEvent) {

            if ($scope._eventDetail.IsSeriesIndividual === true) {
                var evtPaySlider = function () {
                    $("#radOnlyEvent").modal("hide");

                    var eventIds = [];
                    for (var i = 0; i < $scope._selectedGroupEvents.length; i++) {
                        eventIds.push($scope._selectedGroupEvents[i].EventMetaId);
                    }

                    $scope.$broadcast('openEventPaymentSlider', {
                        EventMetaIds: eventIds,
                        EventTitle: $scope._eventDetail.EventTitle,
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
        global.sliderResize();

    }]);

})(angular.module('PlayerModuleSPA'));