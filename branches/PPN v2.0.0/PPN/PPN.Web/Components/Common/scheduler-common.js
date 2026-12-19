
/**** scheduler services ***/

(function (app) {

    app.service('ServicesForScheduleDate', ['$http', '$q', function ($http, $q) {
        var _startDate = '';
        var _endDate = '';
        this.setStartDate = function (startDate) {
            _startDate = startDate;
        };
        this.getStartDate = function () {
            return _startDate;
        };
    }]);

    app.service('ServicesForEventList', ['$http', '$q', function ($http, $q) {
        var GetEventList = [];

        return {
            getData: function () {
                return GetEventList;
            },
            setData: function (newFormData) {
                GetEventList = newFormData;
            },
            resetData: function () {
                GetEventList = [];
            }
        };
    }]);

    app.factory('schedulerdialogService', ['$q', function ($q) {
        function showDialog(title, message) {
            var deferred = $q.defer();
            var html =
                '<div id="myDialogWindow" style="visibility:visible"> ' +
                ' <div style="text-align: center; width:100%"> ' +
                '   <div style="margin:10px 0 15px 0">' + message + '</div> ' +
                '<div><textarea name="remarks" class="form-control" rows="3" id="customNotificationMessage" placeholder="Enter your message"></textarea></div>' +
                '   <button class="k-button k-primary" id="yesButton">Yes</button> ' +
                '   <button class="k-button" id="noButton"">No</button> ' +
                '   </div> ' +
                '</div> ';
            $('body').append(html);
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                actions: []
            });
            var dialog = windowDiv.data("kendoWindow");
            $('#yesButton').click(function (e) {
                var customNotificationMessage = ($('#customNotificationMessage').val());
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.resolve(customNotificationMessage);
            });
            $('#noButton').click(function (e) {
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.reject();
            });
            dialog.center();
            dialog.open();
            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;
            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });
            }, 100);
            return deferred.promise;
        }
        return { showDialog: showDialog };
    }]);

    app.factory('schedulerdialogReminderService', ['$q', function ($q) {
        function showDialog(title, message) {
            var deferred = $q.defer();

            //var html =
            //    '<div id="myDialogWindow" style="visibility:visible"> ' +
            //    ' <div style="text-align: center; width:100%"> ' +
            //    '   <div style="margin:10px 0 15px 0">' + message + '</div> ' +
            //    '<div>' +
            //    +'<input type="radio"  name="r" value="radio1"/> Signuped player/coach' +
            //    +'<input type="radio"  name="r" value="radio2"/> All invitees' +
            //    '</div > ' +
            //    '   <button class="k-button k-primary" id="yesButton">Yes</button> ' +
            //    '   <button class="k-button" id="noButton"">No</button> ' +
            //    '   </div> ' +
            //    '</div> ';


            var html = '<div id="myDialogWindow" style="visibility:visible"> ' +
                ' <div style="text-align: center; width:100%"> ' +
                '   <div style="margin:10px 0 15px 0">' + message + '</div> ' +
                '<div><input type="radio"  name="r" value="signuped"/><span style="margin-right:30px;"> Only Signed Up player/coach</span>' +
                '<input type="radio"  name="r" value="allinvitees"/> All invitees' +
                '</div>' +
                '<div class="myDialogWindowNote"><span>(<i>Note</i>: Only Push Notifications are sent but not emails.)</span></div>' +
                '  <div class="myDialogWindowBtn"> <button class="k-button k-primary" id="yesButton">Yes</button> ' +
                '   <button class="k-button" id="noButton"">No</button> </div>' +
                '   </div> ' +
                '</div> ';

            $('body').append(html);
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                actions: []
            });
            var dialog = windowDiv.data("kendoWindow");
            $('#yesButton').click(function (e) {
                var radioValue = $("input:radio[name='r']:checked").val();  //$('#customNotificationMessage').val();
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.resolve(radioValue);
            });
            $('#noButton').click(function (e) {
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.reject();
            });
            dialog.center();
            dialog.open();
            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;
            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });
            }, 100);
            return deferred.promise;
        }
        return { showDialog: showDialog };
    }]);

    app.factory('sharedEventDataService', function () {
        var formData = {};

        return {
            getData: function () {
                //You could also return specific attribute of the form data instead
                //of the entire data
                return formData;
            },
            setData: function (newFormData) {
                //You could also set specific attribute of the form data instead
                formData = newFormData;
            },
            setFieldValue: function (field, value) {
                if (formData) {
                    formData[field] = value;
                }
            },
            resetData: function () {
                //To be called when the data stored needs to be discarded
                formData = {};
            }
        };
    });


    app.factory('SchedulerService', ['API', 'schedulerdialogService', 'dialogService', 'blockUI', 'ServicesForScheduleDate', 'ServicesForEventList', '$timeout',
        '$interval', '$location', '$upload', 'inform', 'seriesIndividualDialogService', 'alertService', 'sharedEventDataService',
        'localStorageService', 'PermissionService', 'schedulerdialogServiceDDL', '$filter', 'schedulerdialogReminderService',
        function (API, schedulerdialogService, dialogService, blockUI, ServicesForScheduleDate, ServicesForEventList, $timeout, $interval, $location,
            $upload, inform, seriesIndividualDialogService, alertService, sharedEventDataService, localStorageService, PermissionService, schedulerdialogServiceDDL, $filter, schedulerdialogReminderService, ) {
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
            var _seasonId = 0;


            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }
            var isOpenDeleteConfirmDialog = false;
            var deleteAllIndividualEvents = false;
            if (localStorage._OrgSeasonId) {
                _seasonId = localStorage._OrgSeasonId;
            }
            var _isCoach = localStorage["_UserType"] === "Coach" ? true : false;
            var _isPlayer = localStorage["_UserType"] === "Player" ? true : false;

            var _isOrgAdmin = false;
            var _sportsID = 0;
            if (_isCoach) {
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = localStorage._OrgSportsId;
                }

                // coach role
                var roleName = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'RoleName');
                _isOrgAdmin = (roleName === "Org_Admin" || roleName === "Org_Executive") ? true : false;
            }
            else if (_isPlayer) {
                if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                    _sportsID = localStorage._SelectedSportsId;
                }
            }
            //if parent
            var _isParent = localStorage["_UserType"] === "Parent" ? true : false;
            var _selectedChildUserId = 0;
            var _selectedChildSprotsId = 0;
            if (_isParent) {
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
                _selectedChildSprotsId = localStorageService.getSelectedChildSportsId();
            }

            var isTryoutEvent = false;
            var editEventUID = '';
            var openEventEditDialog = false;
            var eventTypeIdValue;
            var allPlayerFlag;
            var teamAndPlayerList = [];
            var allPlayerId = _seasonId + ":" + "S";
            var porgramtypeid = 0;
            var cStartDate,
                cEndDate,
                cProgramTemplateId,
                addNewEvent = true;

            checButtonClick = true;
            checkDestroyCondition = false;
            recurrenceExceptionLength = 0;
            //To handle recurrence rule change
            var oldFrequency = "", newFrequency = "";
            var deleteID = 0;
            var hasRecurrenceException = false;
            var unSubscribeFlage = false;
            var callApiBySearchEventTitle = false;
            var editEventBySearchEventTitle = false;
            var sDate = new Date();
            var eDate = new Date();
            var oldInvitees = [];
            var oldEmailInvitees = [];
            var oldCoachInvitees = [];
            var self = this;
            var spliceString = function (string, index, numToDelete, char) {
                return string.substr(0, index) + char + string.substr(index + numToDelete);
            };

            var isNewInviteesAdd = false;
            var newInviteeAddAndDetailChange = false;

            var defaultProgramTypeCode = '';

            var mapEventDetail = function (fromObj, toObj) {
                toObj.eventMetaId = fromObj.EventMetaId;
                toObj.isTeamEvent = fromObj.IsTeamEvent;
                toObj.seasonTeamId = fromObj.SeasonTeamId;
                toObj.description = fromObj.Description;
                toObj.checkAttendance = fromObj.CheckAttendance;
                //For Products and Services
                toObj.productShortName = fromObj.ProductShortName;
                toObj.productShortDescription = fromObj.ProductShortDescription;

                toObj.remarks = fromObj.Remarks;
                toObj.eventTimezone = fromObj.EventTimeZone;
                toObj.isSignUpRequired = fromObj.IsSignUpRequired;
                toObj.eventStatusId = fromObj.EventStatusId;
                //   toObj.location = fromObj.Location;
                //if (fromObj.SignUpDueDate === null || fromObj.SignUpDueDate === '') {
                //    toObj.signUpDueDate = moment(currentFullDate.toString()).format('MM/DD/YYYY');
                //}
                //else {
                //    toObj.signUpDueDate = moment(fromObj.SignUpDueDate).format('MM/DD/YYYY');
                //    var syncTimezoneOffset = parseInt(new Date().getTimezoneOffset(), 10);
                //    toObj.signUpDueDate = moment(toObj.signUpDueDate).add(syncTimezoneOffset, 'seconds').format('MM/DD/YYYY');
                //}
                toObj.isPublished = fromObj.IsPublished;
                //toObj.programTemplateName = fromObj.ProgramTemplateName;
                toObj.feeAmount = fromObj.FeeAmount;
                toObj.visibilityFlag = fromObj.VisibilityFlag;
                toObj.maxMemberAllowed = fromObj.MaxMemberAllowed;
                toObj.isOrganizationEvent = fromObj.IsOrganizationEvent;
                toObj.isPublicEvent = fromObj.IsPublicEvent;
                toObj.waitingListAllowed = fromObj.WaitingListAllowed;

                toObj.coachPaysForEvent = fromObj.CoachPaysForEvent; //Added for Coach fee flag
                toObj.disableCashCheck = fromObj.DisableCashCheck; //Added for Coach fee flag

                toObj.attendees = fromObj.Attendees;
                toObj.eventCoaches = fromObj.EventCoaches;
                toObj.isPrivate = fromObj.IsPrivate;
                toObj.importanceLevel = fromObj.ImportanceLevel;
                toObj.isGameRoster = fromObj.IsGameRoster;
                toObj.isRosterApproved = fromObj.ISRosterApproved;
                toObj.opponent = fromObj.Opponent;
                toObj.opponentTeamId = fromObj.opponentTeamId;
                toObj.opponentTeamGameRosterId = fromObj.opponentTeamGameRosterId;

                //toObj.recurrenceException = fromObj.RecurrenceException;//
                toObj.recurrenceRule = fromObj.RecurrenceRule;
                //toObj.startDate = moment.utc(fromObj.StartDate).format('MM/DD/YYYY h:mm A');// fromObj.start;
                //toObj.endDate = moment.utc(fromObj.EndDate).format('MM/DD/YYYY h:mm A');//fromObj.end;
                toObj.ageGroupId = fromObj.AgeGroupId;
                //toObj.programTypeCode = fromObj.ProgramTypeCode;

                if (fromObj.ProgramTypeCode && fromObj.ProgramTypeCode != '0') {
                    toObj.programTypeCode = fromObj.ProgramTypeCode;
                } else {
                    toObj.programTypeCode = defaultProgramTypeCode;
                }

                //toObj.programTypeId = fromObj.ProgramTypeCode;
                toObj.emailInvitees = fromObj.EmailInvitees;
                toObj.invitees = fromObj.Invitees;
                toObj.reminderTime = parseInt(fromObj.ReminderTime);
                toObj.allPlayerFlag = fromObj.AllPlayerFlag;
                toObj.programTemplateId = fromObj.ProgramTemplateId;
                toObj.createdOn = fromObj.CreatedOn;
                toObj.createdBy = fromObj.CreatedBy;
                toObj.lastUpdatedOn = fromObj.LastUpdatedOn;
                toObj.lastUpdatedBy = fromObj.LastUpdatedBy;
                //toObj.teamRosterStatus = fromObj.TeamRosterStatus;
                toObj.surveyId = fromObj.SurveyId;
                toObj.surveyStatus = fromObj.SurveyStatus;
                toObj.hasSurvey = fromObj.HasSurvey;
                toObj.tournamentUrl = fromObj.TournamentUrl;
                toObj.offeredSeasonId = fromObj.OfferedSeasonId;

                if (toObj.recurrenceId && (!toObj.eventMetaId || toObj.eventMetaId === '0')) {
                    $.get(apiURL + "/Values/ConvertTimeFromUtc?dateTime=" + moment.utc(toObj.start).format().replace("+", "%2B") + "&userTimezone=" + fromObj.EventTimeZone).success(function (data) {
                        toObj.startDate = moment.utc(data).format('MM/DD/YYYY h:mm A');
                    });
                    $.get(apiURL + "/Values/ConvertTimeFromUtc?dateTime=" + moment.utc(toObj.end).format().replace("+", "%2B") + "&userTimezone=" + fromObj.EventTimeZone).success(function (data) {
                        toObj.endDate = moment.utc(data).format('MM/DD/YYYY h:mm A');;
                    });
                }
                else {
                    toObj.startDate = moment.utc(fromObj.StartDate).format('MM/DD/YYYY h:mm A');// fromObj.start;
                    toObj.endDate = moment.utc(fromObj.EndDate).format('MM/DD/YYYY h:mm A');//fromObj.end;
                }

                if (fromObj.LocationId) {
                    toObj.locationId = fromObj.LocationId;
                } else {
                    toObj.locationId = '';
                }

                toObj.userTimezone = global.userTimezoneOffset;
                toObj.hasInvitees = fromObj.HasInvitees;
                toObj.eventTypeId = fromObj.EventTypeId;
                toObj.creditCardFeesByInvitee = fromObj.CreditCardFeesByInvitee;
                toObj.transactionFeesByInvitee = fromObj.TransactionFeesByInvitee;

                toObj.enablePaymentSystem = fromObj.EnablePaymentSystem;
                toObj.enableCashNCheque = fromObj.EnableCashNCheque;

                toObj.discountIds = fromObj.DiscountIds;
                toObj.discountList = fromObj.DiscountList;
                toObj.discountAmount = fromObj.DiscountAmount;

                toObj.eventImage = fromObj.EventImage;
                toObj.eventImageRemove = false;
                toObj.eventDocument = fromObj.EventDocument;
                toObj.eventDocumentRemove = false;

                toObj.playerCanExecute = fromObj.PlayerCanExecute;

                toObj.isSeriesIndividual = fromObj.IsSeriesIndividual;
                toObj.addNewInviteesInAllIndividualEvents = false;

                toObj.eventList = fromObj.EventList;
                toObj.seasonName = fromObj.SeasonName;

                toObj.reservationId = fromObj.ReservationId;
                toObj.reservationTitle = fromObj.ReservationTitle;
                toObj.stationName = fromObj.StationName;

                if (!fromObj.OpponentTeamId && fromObj.Opponent) {
                    toObj.opponentTeamId = -1;
                } else {
                    toObj.opponentTeamId = fromObj.OpponentTeamId;
                }
                return toObj;
            };

            var commonBlock = blockUI.instances.get('commonBlockUI');

            var checkEventDataIsChanged = function (prevEventData, newEventData) {
                var isChanged = false;

                var cStartDate = moment.utc(prevEventData.StartDateWithTimeZone).format('MM/DD/YYYY h:mm A');
                var cEndDate = moment.utc(prevEventData.EndDateWithTimeZone).format('MM/DD/YYYY h:mm A');

                var allplayerFlagForNotification = newEventData.AllPlayerFlag;
                var lengOfOldInvitees = 0;
                var lengthOfCurrentInvitees = 0;
                if (oldInvitees && oldInvitees.length > 0) {
                    lengOfOldInvitees = oldInvitees.length;
                }
                if (newEventData.Attendees && newEventData.Attendees.length > 0) {
                    lengthOfCurrentInvitees = newEventData.Attendees.length;
                }
                var isInviteeChange = false;
                if (lengthOfCurrentInvitees > lengOfOldInvitees) {
                    isInviteeChange = true;
                    isChanged = true;

                    //for notification dialog
                    isNewInviteesAdd = true;
                    if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                        newInviteeAddAndDetailChange = true;
                    }

                    return isChanged;
                } else {
                    for (var n = 0; n < lengthOfCurrentInvitees; n++) {
                        isInviteeChange = false;
                        var countInvitee = global.getMatchedCountByProperty(oldInvitees, 'ID', newEventData.Attendees[n]);
                        if (countInvitee < 1) {
                            isInviteeChange = true;
                            isChanged = true;

                            //for notification dialog
                            isNewInviteesAdd = true;
                            if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                                newInviteeAddAndDetailChange = true;
                            }

                            return isChanged;

                        }
                    }
                }

                var lengthOfOldEmailInvitees = 0;
                var lengthOfNewEmailInvitees = 0;
                var lengthOfOldCoachInvitees = 0;
                var lengthOfNewCoachInvitees = 0;
                if (oldEmailInvitees && oldEmailInvitees.length > 0) {
                    lengthOfOldEmailInvitees = oldEmailInvitees.length;
                }
                if (newEventData.EmailInvitees && newEventData.EmailInvitees.length > 0) {
                    lengthOfNewEmailInvitees = newEventData.EmailInvitees.length;
                }
                if (oldCoachInvitees && oldCoachInvitees.length > 0) {
                    lengthOfOldCoachInvitees = oldCoachInvitees.length;
                }
                if (newEventData.EventCoaches && newEventData.EventCoaches.length > 0) {
                    lengthOfNewCoachInvitees = newEventData.EventCoaches.length;
                }
                var isEmailInviteeChange = false;
                var isCoachInviteeChange = false;



                if (lengthOfNewEmailInvitees > oldEmailInvitees) {
                    isEmailInviteeChange = true;
                    isChanged = true;

                    ///For Notification Dialog
                    isNewInviteesAdd = true;
                    if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                        newInviteeAddAndDetailChange = true;
                    }

                    return isChanged;
                } else {
                    //function (arr, arrProp, matchValue)
                    for (var n = 0; n < lengthOfNewEmailInvitees; n++) {
                        isEmailInviteeChange = false;
                        var countInviteeEmail = global.getMatchedCountByProperty(newEventData.EmailInvitees, 'text', oldEmailInvitees[n]);
                        if (countInviteeEmail < 1) {
                            isEmailInviteeChange = true;
                            isChanged = true;

                            ///For Notification Dialog
                            isNewInviteesAdd = true;
                            if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                                newInviteeAddAndDetailChange = true;
                            }

                            return isChanged;
                            break;
                        }
                    }
                }
                //COACH INVITEES CHANGE CASE FOR NOTIFICATON DIALOG
                if (lengthOfNewCoachInvitees > lengthOfOldCoachInvitees) {
                    isCoachInviteeChange = true;
                    isChanged = true;

                    ///For Notification Dialog
                    isNewInviteesAdd = true;
                    if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                        newInviteeAddAndDetailChange = true;
                    }

                    return isChanged;
                } else {
                    if (lengthOfNewCoachInvitees == lengthOfOldCoachInvitees) {
                        isCoachInviteeChange = false;
                        if (newEventData.EventCoaches) {
                            newEventData.EventCoaches = newEventData.EventCoaches.map(function (e) { return e.toString() });
                            for (var n = 0; n < lengthOfNewCoachInvitees; n++) {
                                isCoachInviteeChange = false;
                                var countInviteeCoach = newEventData.EventCoaches.indexOf(oldCoachInvitees[n].toString());
                                if (countInviteeCoach < 0) {
                                    isCoachInviteeChange = true;
                                    isChanged = true;

                                    //For notification dialog
                                    ///For Notification Dialog
                                    isNewInviteesAdd = true;
                                    if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                                        newInviteeAddAndDetailChange = true;
                                    }

                                    return isChanged;
                                    break;
                                }
                            }
                        }
                    } else {
                        isCoachInviteeChange = true;
                        isChanged = true;
                        return isChanged;
                    }
                }

                if (newEventData.LocationId === null || newEventData.LocationId === '0') {
                    newEventData.LocationId = '';
                }

                if (prevEventData.LocationId === null || prevEventData.LocationId === '0') {
                    prevEventData.LocationId = '';
                }

                if (isNewInviteesAdd && (newEventData.LocationId != prevEventData.LocationId || newEventData.EventTitle != prevEventData.EventTitle || newEventData.StartDate != cStartDate || newEventData.EndDate != cEndDate)) {
                    newInviteeAddAndDetailChange = true;
                }

                if (((((newEventData.EventCoaches && newEventData.EventCoaches.length > 0) || isCoachInviteeChange) || (newEventData.EmailInvitees && newEventData.EmailInvitees.length > 0) || (newEventData.Attendees && newEventData.Attendees.length > 0)) &&

                    (isInviteeChange || newEventData.StartDate != cStartDate ||
                        newEventData.EndDate != cEndDate ||
                        newEventData.LocationId != prevEventData.LocationId ||
                        newEventData.EventTypeId != prevEventData.EventTypeId ||
                        newEventData.EventTitle != prevEventData.EventTitle ||
                        newEventData.EventTimeZone != prevEventData.EventTimeZone ||
                        isEmailInviteeChange ||
                        isCoachInviteeChange ||
                        newEventData.EventStatusId != prevEventData.EventStatusId || newEventData.IsOrganizationEvent)) ||

                    (newEventData.IsTeamEvent && ((prevEventData.SeasonTeamId != newEventData.SeasonTeamId) || newEventData.StartDate != cStartDate ||
                        newEventData.EndDate != cEndDate ||
                        newEventData.LocationId != prevEventData.LocationId ||
                        newEventData.EventTypeId != prevEventData.EventTypeId ||
                        newEventData.EventTitle != prevEventData.EventTitle ||
                        newEventData.EventStatusId != prevEventData.EventStatusId ||
                        newEventData.EventTimeZone != prevEventData.EventTimeZone)) ||

                    (newEventData.IsOrganizationEvent && ((prevEventData.SeasonTeamId != newEventData.SeasonTeamId) || newEventData.StartDate != cStartDate ||
                        newEventData.EndDate != cEndDate ||
                        newEventData.LocationId != prevEventData.LocationId ||
                        newEventData.EventTypeId != prevEventData.EventTypeId ||
                        newEventData.EventTitle != prevEventData.EventTitle ||
                        newEventData.EventStatusId != prevEventData.EventStatusId ||
                        newEventData.EventTimeZone != prevEventData.EventTimeZone)) ||
                    allplayerFlagForNotification ||

                    (prevEventData.RecurrenceRule != newEventData.RecurrenceRule && ((prevEventData.SeasonTeamId != newEventData.SeasonTeamId) || newEventData.StartDate != cStartDate ||
                        newEventData.EndDate != cEndDate ||
                        newEventData.LocationId != prevEventData.LocationId ||
                        newEventData.EventTypeId != prevEventData.EventTypeId ||
                        newEventData.EventTitle != prevEventData.EventTitle ||
                        newEventData.EventStatusId != prevEventData.EventStatusId ||
                        newEventData.EventTimeZone != prevEventData.EventTimeZone))) {

                    isChanged = true;
                    return isChanged;
                } else {
                    return isChanged;
                }

            };

            // Check used for IsSeriesIndividual = true (WIP)
            var isEventDetailChanged = function (prevEventData, newEventData, extraData) {
                // generate fields that are changed (alphabetically)
                var changedFields = [];

                //Skip unnecessary fields
                prevEventData.EventList = [];
                newEventData.EventList = [];

                prevEventData.AllDayFlag = !!prevEventData.AllDayFlag;
                newEventData.AllDayFlag = !!newEventData.AllDayFlag;
                if (prevEventData.AllDayFlag !== newEventData.AllDayFlag) {
                    changedFields.push("All Day Event");
                }

                prevEventData.CheckAttendance = !!prevEventData.CheckAttendance;
                newEventData.CheckAttendance = !!newEventData.CheckAttendance;
                if (prevEventData.CheckAttendance !== newEventData.CheckAttendance) {
                    changedFields.push("Attendance");
                }

                //For Product and Services
                if (prevEventData.ProductShortName !== newEventData.ProductShortName) {
                    changedFields.push("Category");
                }
                if (prevEventData.ProductShortDescription !== newEventData.ProductShortDescription) {
                    changedFields.push("Brief Info");
                }

                if (prevEventData.CreditCardFeesByInvitee !== newEventData.CreditCardFeesByInvitee) {
                    changedFields.push("Attendee Pays CC Fee");
                }
                if (prevEventData.Description !== newEventData.Description) {
                    changedFields.push("Description");
                }

                prevEventData.DiscountIds = prevEventData.DiscountIds ? prevEventData.DiscountIds : [];
                if (prevEventData.DiscountList) {
                    for (var i = 0; i < prevEventData.DiscountList.length; i++) {
                        prevEventData.DiscountIds.push(prevEventData.DiscountList[i].DiscountId);
                    }
                }
                newEventData.DiscountIds = newEventData.DiscountIds ? newEventData.DiscountIds : [];
                if (!global.compareArrays(prevEventData.DiscountIds, newEventData.DiscountIds)) {
                    changedFields.push("Discount coupons");
                }

                oldEmailInvitees = oldEmailInvitees ? oldEmailInvitees : [];
                newEventData.EmailInvitees = newEventData.EmailInvitees ? newEventData.EmailInvitees : [];
                if (!global.compareArrays(oldEmailInvitees, newEventData.EmailInvitees)) {
                    changedFields.push("Email Invitees");
                }

                try {
                    if (moment(prevEventData.EndDate).format("MM/DD/YYYY") !== moment(newEventData.EndDate).format("MM/DD/YYYY")) {
                        changedFields.push("End Date");
                    }
                } catch (e) { }

                var tempEventCoaches = [];
                prevEventData.EventCoaches = prevEventData.EventCoaches ? prevEventData.EventCoaches : [];
                if (prevEventData.EventCoaches) {
                    for (var i = 0; i < prevEventData.EventCoaches.length; i++) {
                        tempEventCoaches.push(parseInt(prevEventData.EventCoaches[i]));
                    }
                    prevEventData.EventCoaches = tempEventCoaches;
                }
                newEventData.EventCoaches = newEventData.EventCoaches ? newEventData.EventCoaches : [];
                if (!global.compareArrays(prevEventData.EventCoaches, newEventData.EventCoaches)) {
                    changedFields.push("Event Coaches");
                }

                //if (extraData.evtDocRemove === true) {
                //    changedFields.push("Event Document");
                //}
                //else if (extraData.evtDocFilesLength) {
                //    changedFields.push("Event Document");
                //}

                //if (!extraData.eventImage && !!prevEventData.EventImage) {
                //    changedFields.push("Event Image");
                //}
                //else if (!!extraData.eventImage) {
                //    if (extraData.eventImage.indexOf('base64') > -1) {
                //        changedFields.push("Event Image");
                //    }
                //}

                prevEventData.EventStatusId = prevEventData.EventStatusId ? parseInt(prevEventData.EventStatusId) : 0;
                newEventData.EventStatusId = newEventData.EventStatusId ? parseInt(newEventData.EventStatusId) : 0;
                if (prevEventData.EventStatusId !== newEventData.EventStatusId) {
                    changedFields.push("Event Status");
                }

                if (prevEventData.EventTimeZone !== newEventData.EventTimeZone) {
                    changedFields.push("Event TimeZone");
                }
                if (prevEventData.EventTitle !== newEventData.EventTitle) {
                    changedFields.push("Event Title");
                }

                prevEventData.EventTypeId = prevEventData.EventTypeId ? parseInt(prevEventData.EventTypeId) : 0;
                newEventData.EventTypeId = newEventData.EventTypeId ? parseInt(newEventData.EventTypeId) : 0;
                if (prevEventData.EventTypeId !== newEventData.EventTypeId) {
                    changedFields.push("Event Type");
                }

                prevEventData.FeeAmount = prevEventData.FeeAmount ? parseFloat(prevEventData.FeeAmount) : 0;
                newEventData.FeeAmount = newEventData.FeeAmount ? parseFloat(newEventData.FeeAmount) : 0;
                if (prevEventData.FeeAmount !== newEventData.FeeAmount) {
                    changedFields.push("Event Fee");
                }
                if (prevEventData.HasSurvey !== newEventData.HasSurvey) {
                    changedFields.push("Survey Flag");
                }
                if (prevEventData.ImportanceLevel !== newEventData.ImportanceLevel) {
                    changedFields.push("Importance Level");
                }

                prevEventData.IsOrganizationEvent = !!prevEventData.IsOrganizationEvent;
                newEventData.IsOrganizationEvent = !!newEventData.IsOrganizationEvent;
                if (prevEventData.IsOrganizationEvent !== newEventData.IsOrganizationEvent) {
                    changedFields.push("Organization Event");
                }

                if (prevEventData.IsPrivate !== newEventData.IsPrivate) {
                    changedFields.push("Private Event");
                }
                if (prevEventData.IsPublicEvent !== newEventData.IsPublicEvent) {
                    changedFields.push("Publish");
                }
                if (prevEventData.IsSignUpRequired !== newEventData.IsSignUpRequired) {
                    changedFields.push("Signup Required");
                }
                if (prevEventData.IsTeamEvent !== newEventData.IsTeamEvent) {
                    changedFields.push("Team Event");
                }

                prevEventData.LocationId = prevEventData.LocationId ? parseInt(prevEventData.LocationId) : 0;
                newEventData.LocationId = newEventData.LocationId ? parseInt(newEventData.LocationId) : 0;
                if (prevEventData.LocationId !== newEventData.LocationId) {
                    changedFields.push("Location");
                }

                prevEventData.MaxMemberAllowed = prevEventData.MaxMemberAllowed ? parseInt(prevEventData.MaxMemberAllowed) : 100;
                newEventData.MaxMemberAllowed = newEventData.MaxMemberAllowed ? parseInt(newEventData.MaxMemberAllowed) : 100;
                if (prevEventData.MaxMemberAllowed !== newEventData.MaxMemberAllowed) {
                    changedFields.push("Event Limit");
                }

                prevEventData.OfferedSeasonId = prevEventData.OfferedSeasonId ? parseInt(prevEventData.OfferedSeasonId) : 0;
                newEventData.OfferedSeasonId = newEventData.OfferedSeasonId ? parseInt(newEventData.OfferedSeasonId) : 0;
                if (prevEventData.OfferedSeasonId !== newEventData.OfferedSeasonId) {
                    changedFields.push("Offered Season");
                }
                if (prevEventData.Opponent !== newEventData.Opponent) {
                    changedFields.push("Opponent");
                }
                if (prevEventData.PlayerCanExecute !== newEventData.PlayerCanExecute) {
                    changedFields.push("Can Player Execute");
                }

                prevEventData.ProgramTemplateId = prevEventData.ProgramTemplateId ? parseInt(prevEventData.ProgramTemplateId) : 0;
                newEventData.ProgramTemplateId = newEventData.ProgramTemplateId ? parseInt(newEventData.ProgramTemplateId) : 0;
                if (prevEventData.ProgramTemplateId !== newEventData.ProgramTemplateId) {
                    changedFields.push("Program Template");
                }

                prevEventData.ProgramTypeCode = prevEventData.ProgramTypeCode ? prevEventData.ProgramTypeCode : "";
                newEventData.ProgramTypeCode = newEventData.ProgramTypeCode ? newEventData.ProgramTypeCode : "";
                if (extraData.showHideProgramType && (prevEventData.ProgramTypeCode !== newEventData.ProgramTypeCode)) {
                    changedFields.push("Program Type");
                }

                if (prevEventData.Remarks !== newEventData.Remarks) {
                    changedFields.push("Remarks");
                }

                prevEventData.ReminderTime = prevEventData.ReminderTime ? parseInt(prevEventData.ReminderTime) : 0;
                newEventData.ReminderTime = newEventData.ReminderTime ? parseInt(newEventData.ReminderTime) : 0;
                if (prevEventData.ReminderTime !== newEventData.ReminderTime) {
                    changedFields.push("Reminder Time");
                }

                prevEventData.SeasonTeamId = prevEventData.SeasonTeamId ? parseInt(prevEventData.SeasonTeamId) : 0;
                newEventData.SeasonTeamId = newEventData.SeasonTeamId ? parseInt(newEventData.SeasonTeamId) : 0;
                if (prevEventData.SeasonTeamId !== newEventData.SeasonTeamId) {
                    changedFields.push("Season Team");
                }

                try {
                    if (moment(prevEventData.StartDate).format("MM/DD/YYYY") !== moment(newEventData.StartDate).format("MM/DD/YYYY")) {
                        changedFields.push("Start Date");
                    }
                } catch (e) { }

                prevEventData.SurveyId = prevEventData.SurveyId ? parseInt(prevEventData.SurveyId) : 0;
                newEventData.SurveyId = newEventData.SurveyId ? parseInt(newEventData.SurveyId) : 0;
                if (prevEventData.SurveyId !== newEventData.SurveyId) {
                    changedFields.push("Survey Form");
                }
                if (prevEventData.TournamentUrl !== newEventData.TournamentUrl) {
                    changedFields.push("Tournament Url");
                }
                if (prevEventData.TransactionFeesByInvitee !== newEventData.TransactionFeesByInvitee) {
                    changedFields.push("Attendee Pays Tr Fee");
                }

                //Added for Coach fee flag
                if (prevEventData.CoachPaysForEvent !== newEventData.CoachPaysForEvent) {
                    changedFields.push("Coach Pays Event Fee?");
                }

                //Added to disable cash check payment for user
                if (prevEventData.DisableCashCheck !== newEventData.DisableCashCheck) {
                    changedFields.push("Disable Cash/Check Payment");
                }

                if (prevEventData.VisibilityFlag !== newEventData.VisibilityFlag) {
                    changedFields.push("Visibility");
                }
                if (prevEventData.WaitingListAllowed !== newEventData.WaitingListAllowed) {
                    changedFields.push("Waiting List Allowed");
                }
                return changedFields;
            }

            var isPrivateFunction = function () {
                $("#privateEvent").parent().addClass("isPrivate");
                $("#organizationEvent").data("kendoMobileSwitch").check(false);
                $("#organizationEvent").data("kendoMobileSwitch").trigger('change');
                $("#organizationEvent").data("kendoMobileSwitch").enable(false);
                //Team Event
                $("#teamEventId").data("kendoMobileSwitch").check(false);
                $("#teamEventId").data("kendoMobileSwitch").trigger('change');
                $("#teamEventId").data("kendoMobileSwitch").enable(false);
                //All Player invitees
                $("#allPlayerInvitees").data("kendoMobileSwitch").check(false);
                $("#allPlayerInvitees").data("kendoMobileSwitch").trigger('change');
                $("#allPlayerInvitees").data("kendoMobileSwitch").enable(false);
            };
            editEventBySearchEventTitle = false;
            var getMyTeamsUrl = '';
            if (localStorage._UserType == 'Coach' && _orgId) {
                getMyTeamsUrl = "/CoachProfile/GetMyTeams/" + _orgId + "/" + _seasonId;
            }
            else if (localStorage._UserType == 'Player') {
                getMyTeamsUrl = "/Profile/GetMyTeams/" + _sportsID;
            }
            var DeleteRecurrenceEvent = 0;
            var isCopyEventClick = false;
            var isAddInIndividualSeries = false;
            var tempAcceptType = "";

            var updateWholeSeriesIndividual = false; // Edit flag for series individual case

            var paymetSetting = null;
            var getOrgPaymentSetting = function () {
                if (_orgId && _orgId !== '0') {
                    API.get("/organization/GetOrgPaymentSettings/" + _orgId).then(function (res) {
                        if (res.Data && res.Data.length) {
                            paymetSetting = {
                                CreditCardFeesByInvitee: res.Data[0].CreditCardFeesByInvitee,
                                TransactionFeesByInvitee: res.Data[0].TransactionFeesByInvitee
                            }
                        }
                    });
                }
            }
            getOrgPaymentSetting();

            var orgTransactionFeeSetting = [];
            var getPPNTransactionFeeSetting = function (orgId) {

                orgTransactionFeeSetting = [];
                var ownerOrgId = _orgId;
                if (orgId && orgId !== '0') {
                    ownerOrgId = orgId;
                }
                if (ownerOrgId && ownerOrgId !== '0') {
                    API.get("/organization/GetPPNTransactionFee/" + ownerOrgId).then(function (res) {

                        if (res.Data && res.Data.length) {
                            orgTransactionFeeSetting = res.Data;
                            try {
                                orgTransactionFeeSetting.sort(function (a, b) { return a.UptoCost - b.UptoCost });
                                //if (groupFeeData) {
                                //    $scope._calculateGroupFeeSummary(groupFeeData.FeeAmount, groupFeeData.CreditCardFeesByInvitee, groupFeeData.TransactionFeesByInvitee);
                                //}
                            } catch (e) {
                                console.log(e);
                            }
                        }
                    });
                }
            }
            getPPNTransactionFeeSetting();

            var scheduler = {
                getSchedulerOptions: function ($scope, filterByCondition) {



                    var schedulerDate = new moment().format('MM/DD/YYYY');
                    var resultDate = ServicesForScheduleDate.getStartDate();
                    if (filterByCondition.moduleName == 'Game' && filterByCondition.arrayView[0].title == 'My-Agenda') {
                        if (resultDate) {
                            schedulerDate = resultDate;
                        }
                    }
                    if (filterByCondition.moduleName == 'TryOut' && filterByCondition.arrayView[0].title == 'My-Agenda') {
                        if (resultDate) {
                            schedulerDate = resultDate;
                        }
                    }

                    if (localStorage._grEventMetaId && localStorage._grEventMetaId !== "0") {
                        schedulerDate = localStorage._grStartDate;
                    }
                    $scope.test = '';
                    var isMobNTab = window.global.isTabOrMobile;
                    if (isMobNTab) {
                        $scope.isTabNMob = true;
                        $scope.makeClassTrue = false;
                    }
                    else {
                        $scope.isTabNMob = false;
                        $scope.makeClassTrue = true;
                    }

                    $scope.evtModel = {
                        CheckAttendance: false
                    };

                    $scope.PublicEventModel = {
                        IsPublicEvent: false
                    };


                    $scope._eventDetail = {};
                    $scope.programType = false;
                    $scope.selectedAgeLevelId = 0;
                    var editEventDetails = {};
                    $scope.AgeGroupId = "";
                    $scope.showAddEventButton = false;
                    $scope.showBtnSignUpForAdmin = false;

                    $scope.selectedSeasionId = 0;

                    $scope.programTypeList = [];
                    $scope.eventTypeListPreLoaded = [];
                    $scope.currentOccCaseIndividualSwitch = false;
                    $scope.setIsAllPlayers = function (val) {
                        if (val) {
                            allPlayerFlag = val;
                        }
                        else {
                            allPlayerFlag = false;
                        }
                    };
                    $scope.toolbarOptions = {
                        items: [
                            { type: "button", text: "New Event" }
                        ]
                    };
                    var height = "600px";
                    if (filterByCondition.moduleName === "CoachMyTeam") {
                        height = "260px";
                    }
                    if (filterByCondition.moduleName === "PlayerMyTeam") {
                        height = "260px";
                    }
                    if (filterByCondition.moduleName === "PerformanceCenter") {
                        height = "365px";
                    }

                    //temporary fixed 
                    var getEventTypelist = function () {
                        var model = {
                            SportsId: _sportsID,
                            OrganizationId: _orgId
                        };
                        API.getWithParams("/EventType/GetEventTypesV2", model).then(function (data) {
                            $scope.eventTypeDataSource1 = data['Data'];
                            $scope.isEventServiceOrProductType = false;
                        });
                    };
                    var mobileShcedulerWindowClose = function () {
                        if ($scope.isTabNMob) {
                            setTimeout(function () {
                                $('.my-agenda-wrapper').css({ 'position': 'relative', 'z-index': 'initial', 'top': 'initial', 'left': 'initial', 'height': 'initial' });
                                if (filterByCondition.moduleName !== "Scheduler" && filterByCondition.moduleName !== "TryOut" && filterByCondition.moduleName !== "Game") {
                                    $('.km-pane-wrapper').css({ 'height': '260px' });
                                }
                                else {
                                    $('.km-pane-wrapper').css({ 'position': 'relative', 'z-index': 'initial', 'top': 'initial', 'left': 'initial', 'height': '900px', 'background-color': '#fff' });
                                };
                            }, 700);
                        }
                        if (!$scope.isTabNMob) {
                            if ($('#TestSchedularSlider').filter(':hidden') && global.openedSliderQue.length != 0) {
                                $('#TestSchedularSliderBody').html('');
                                global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                            }
                        }
                        $scope.RecurrenceEventDate = [];
                    };

                    var mobilSchedulerWindowOpen = function (allowAddEdit) {
                        if (global.openedSliderQue.length > 0) {
                            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
                            var zIndexVal = $(prevOpenedSliderId).css('z-index');
                            zIndexVal = parseInt(zIndexVal) + 5;
                            setTimeout(function () {
                                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });
                            }, 100);
                        }
                        if ($scope.isTabNMob) {
                            setTimeout(function () {
                                var winHeight = $(window).height();
                                if (filterByCondition.moduleName !== "Scheduler" && filterByCondition.moduleName !== "TryOut" && filterByCondition.moduleName !== "Game" && filterByCondition.moduleName !== "ProgramBuilder") {
                                    $('.my-agenda-wrapper').css({ 'position': 'fixed', 'z-index': '10001', 'top': '0', 'left': '0', 'height': '900px', 'background-color': '#fff' });
                                    var myAgendaOffset = $('.main-content').offset().top;
                                    var reqHeight = winHeight - myAgendaOffset;
                                    $('.km-pane-wrapper').css({ 'height': reqHeight });
                                    var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
                                    var zIndexVal = $(prevOpenedSliderId).css('z-index');
                                    zIndexVal = parseInt(zIndexVal) + 1;
                                    $('.km-pane-wrapper').css({ 'z-index': zIndexVal });
                                }
                                else {
                                    $('.km-pane-wrapper').css({ 'position': 'fixed', 'z-index': '10001', 'top': '0', 'left': '0', 'height': winHeight, 'padding-bottom': '50px', 'background-color': '#fff' });
                                    var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
                                    var zIndexVal = $(prevOpenedSliderId).css('z-index');
                                    zIndexVal = parseInt(zIndexVal) + 1;
                                    $('.km-pane-wrapper').css({ 'z-index': zIndexVal });

                                    $('.km-pane-wrapper .km-widget.km-pane').addClass('PoniterEventNoneClass'); //new quick fixes
                                    $('.PoniterEventNoneClass').css({ 'pointer-events': 'all' });  //new quick fixes
                                    $('#defaultSceduler').show();  //new quick fixes
                                }
                            }, 100);
                        } else {
                            var winHeight = $(window).height();
                            if (filterByCondition.moduleName !== "Scheduler" && filterByCondition.moduleName !== "TryOut" && filterByCondition.moduleName !== "Game" && filterByCondition.moduleName !== "ProgramBuilder") {
                                setTimeout(function () {
                                    $('.k-widget.k-window').css({ 'top': '65px' });
                                    $('.k-window-content.k-content').css({ 'overflow-y': 'scroll', 'max-height': winHeight - 130 });
                                }, 2000);
                            }
                        }

                        //overlay loadign image
                        setTimeout(function () {
                            $('.k-overlay').append('<img src="../Content/assets/images/ppn/loading.GIF" style="background-color:#000;position:fixed; top:40%; left:46%;width:45px;" />')
                        }, 10);
                        if (!$scope.isTabNMob && allowAddEdit !== false) {
                            setTimeout(function () {
                                if (global.openedSliderQue.length == 0 || filterByCondition.moduleName == "ProgramBuilder") {
                                    $('#TestSchedularSliderBody').html('');
                                    global.slideModalShow('#TestSchedularSlider', '.page-header', 'F');
                                    global.slideModalMinMax('#TestSchedularSlider', '.page-header');
                                }
                                $('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#TestSchedularSliderBody');
                                $('.k-overlay + .k-widget.k-window').detach();
                                $('.k-overlay').detach();
                            }, 1000);
                        }
                    };
                    var count = 1;
                    var slide = kendo.fx($("#customEditorTemplate")).slideIn("left"),
                        visible = true;
                    //separate url for program evaluation list
                    var tempReadURL = (filterByCondition.moduleName === "PROGRAMEVALUATION") ? "GetEventProgramList" : "GetEventList";
                    var eventReadURL = apiURL + "/Scheduler/" + tempReadURL;

                    var allDaySlot = true;

                    var deviceWidth = $(window).width();
                    var schedulerViewArray = [{ type: scheduler.customAgendaMonthlyView(), title: "Agenda", selected: true }];
                    schedulerViewArray = deviceWidth < 768 ? schedulerViewArray : filterByCondition.arrayView;

                    angular.forEach(schedulerViewArray, function (item, key) {
                        if (item.type === 'day' || item.type === 'week') {
                            item.majorTick = 15;
                        }
                    });


                    // Confirmation msg for OrgEvent = YES
                    $scope.onOrgEventFlagChange = function (isOrgEvent) {
                        if (isOrgEvent) {
                            dialogService
                                .showDialog('Organization Event Confirmation',
                                    'All members from the organization including players and parents will be invited. Are you sure you want to continue?')
                                .then(function () {
                                }, function () {
                                    $("#organizationEvent").data("kendoMobileSwitch").check(false);
                                    $("#organizationEvent").data("kendoMobileSwitch").trigger('change');
                                });
                            setTimeout(function () {
                                var abc = parseInt($('.km-pane-wrapper').css('z-index'));
                                $('.k-widget.k-window').css({ 'z-index': abc + 5 });
                                $('.k-overlay').css({ 'z-index': abc + 1 });
                            }, 1000);
                        }
                    };
                    var schedulerOptions = {
                        date: schedulerDate,
                        //date: new moment().format('03/27/2016'),
                        views: schedulerViewArray, //filterByCondition.arrayView,
                        height: height,// calendarHeight,
                        allDaySlot: allDaySlot,
                        animation: true,
                        timezone: "Etc/UTC",
                        mobile: true,
                        color: true,
                        allDayEventTemplate: function (dataItem) {
                            var tpl = '';
                            var impHtml = "";
                            if (dataItem.importanceLevel == 'H') {
                                impHtml = "<div class='form-group alertIcon' attri='high'><i class='fa fa-fw fa-exclamation'></i></div>" // "<i class='fa fa-fw fa-arrow-up'></i>";
                            }
                            else if (dataItem.importanceLevel == 'L') {
                                impHtml = "<div class='form-group alertIcon' attri='low'><i class='fa fa-fw fa-arrow-down'></i></div>" //"<i class='fa fa-fw fa-arrow-down'></i>";
                            }
                            tpl += "<div class='custom-event1' style='background-color:{{dataItem.color}}'>" +
                                "<span>{{dataItem.eventStatusId == 3 ?'[Cancelled]':''}}{{dataItem.eventStatusId == 2 ?'[Completed]':''}}&emsp;{{dataItem.title}}</span>" +
                                impHtml +
                                "</div>";
                            return tpl;
                        },
                        editable: {
                            editRecurringMode: function (e) {
                                if (e.allowAddEdit) {
                                    return "dialog";
                                }
                                else {
                                    return "occurrence";
                                }
                            },
                            confirmation: false,
                            template: kendo.template($("#customEditorTemplate").html())
                        },

                        change: function () {
                            event.recurrenceRule
                        },
                        dataSource: {
                            sync: function () {
                                //$scope.scheduler.dataSource.read();
                            },
                            batch: false,
                            transport: {
                                autoSync: true,
                                read: {
                                    url: function (options) {
                                        var scheduler = $("#scheduler").data("kendoScheduler");

                                        if (scheduler.viewName() === "coach") {
                                            $('#schdprintexcebtnId').hide();
                                            return apiURL + "/Scheduler/GetEventCoachCalendar";
                                        }
                                        else {
                                            $('#schdprintexcebtnId').show();
                                            return eventReadURL;
                                        }
                                    },
                                    beforeSend: function (xhr) {
                                        xhr.setRequestHeader('Authorization', 'bearer ' + localStorage._Token);
                                    },
                                    complete: function (data) {
                                        data = JSON.parse(data.responseText);
                                        ServicesForEventList.resetData();
                                        ServicesForEventList.setData(data);
                                        $scope.showAddEventButton = true;
                                        commonBlock.stop();
                                        $scope.$apply();

                                        if (localStorage._grEventMetaId && localStorage._grEventMetaId !== "0") {
                                            //var event = $scope.scheduler.dataSource.at(0); // or at(1234)
                                            // $scope.scheduler.editEvent(event);
                                            var currentUrl = window.location.href;
                                            if (currentUrl.includes("gamemanagement"))
                                                $('[event-id=' + localStorage._grEventMetaId + ']').trigger("click");
                                            else
                                                $('[event-id=' + localStorage._grEventMetaId + ']').trigger("dblclick");

                                            localStorage._grEventMetaId = "";
                                            localStorage._grStartDate = "";
                                            /*if (localStorage._grEventBackCount && localStorage._grEventBackCount > 0) {
                                                $('[event-id=' + localStorage._grEventMetaId + ']').trigger("dblclick");
                                                localStorage._grEventBackCount = 0;
                                                localStorage._grEventMetaId = "";
                                                localStorage._grStartDate = "";
                                            }
                                            else {
                                                localStorage._grEventBackCount += 1;
                                            }*/

                                        }

                                    }
                                },
                                update: {
                                    url: function (data) {
                                        if (data.StartDate == undefined && editEventDetails == undefined) {
                                            data.StartDate = moment.utc($scope.startdate).format('MM/DD/YYYY h:mm a');
                                            data.EndDate = moment.utc($scope.enddate).format('MM/DD/YYYY h:mm a');
                                        }
                                        var tempNotify = true;
                                        data.UserTimezone = global.userTimezoneOffset;
                                        // Case: only update "RecurrenceException" field of the series, while creating the new occurence
                                        if (data.RecurrenceRule !== '' && data.RecurrenceException && data.RecurrenceException.length > recurrenceExceptionLength) {
                                            tempNotify = false;
                                            data.IsCopyEvent = false;
                                            // Unsubscribe case for series (reccurence)
                                            if (!data.AllowAddEdit) {
                                                API.delete("/Scheduler/DeleteEventEvaluations/" + data.EventMetaId + "/false/" + unSubscribeFlage + "/" + deleteAllIndividualEvents).then(function (result) {
                                                    try {
                                                        $scope.scheduler.dataSource.read();
                                                    } catch (e) { }
                                                }, function (res) {
                                                    try {
                                                        $scope.scheduler.dataSource.read();
                                                    } catch (e) { }
                                                });
                                                return;
                                            }
                                            data.IsExceptionUpdateOnly = true;
                                            // Remove these if not in use - test & remove
                                            data.ProgramTemplateId = editEventDetails.ProgramTemplateId;
                                            data.IsTeamEvent = editEventDetails.IsTeamEvent;
                                            data.SeasonTeamId = editEventDetails.SeasonTeamId;
                                            data.Description = editEventDetails.Description;
                                            data.CheckAttendance = editEventDetails.CheckAttendance;

                                            //For products and services
                                            data.ProductShortName = editEventDetails.ProductShortName;
                                            data.ProductShortDescription = editEventDetails.ProductShortDescription;

                                            data.Remarks = editEventDetails.Remarks;
                                            data.IsSignUpRequired = editEventDetails.IsSignUpRequired;
                                            data.IsPublished = editEventDetails.IsPublished;
                                            data.FeeAmount = editEventDetails.FeeAmount;
                                            data.VisibilityFlag = editEventDetails.VisibilityFlag;
                                            data.MaxMemberAllowed = editEventDetails.MaxMemberAllowed;
                                            data.IsOrganizationEvent = editEventDetails.IsOrganizationEvent;
                                            data.IsPublicEvent = editEventDetails.IsPublicEvent;
                                            data.WaitingListAllowed = editEventDetails.WaitingListAllowed;
                                            data.CoachPaysForEvent = editEventDetails.CoachPaysForEvent; //Flag for Coach fee
                                            data.DisableCashCheck = editEventDetails.DisableCashCheck; //Flag to disable cash check fee for user

                                            //data.Attendees = editEventDetails.Attendees;
                                            data.EventCoaches = editEventDetails.EventCoaches;
                                            data.Opponent = editEventDetails.Opponent;
                                            data.OpponentTeamId = editEventDetails.OpponentTeamId;
                                            data.opponentTeamGameRosterId = editEventDetails.opponentTeamGameRosterId;

                                            data.AgeGroupId = editEventDetails.AgeGroupId;
                                            data.ProgramTypeCode = editEventDetails.ProgramTypeCode;
                                            data.EmailInvitees = editEventDetails.EmailInvitees;
                                            data.SurveyId = editEventDetails.SurveyId;
                                            data.HasSurvey = editEventDetails.HasSurvey;
                                            if (!data.SurveyId) {
                                                data.SurveyId = 0;
                                            }
                                            try {
                                                data.ReminderTime = parseInt(editEventDetails.ReminderTime);
                                            } catch (e) {
                                                console.log(e);
                                            }
                                            data.AllPlayerFlag = editEventDetails.AllPlayerFlag;
                                            data.StartDate = editEventDetails.StartDate;
                                            data.EndDate = editEventDetails.EndDate;
                                            data.OfferedSeasonId = editEventDetails.OfferedSeasonId;
                                        }
                                        else {
                                            data.IsExceptionUpdateOnly = false;
                                        }
                                        data.ProgramTemplateId = $scope.programTemplateId;
                                        data.Attendees = $scope.attendeesIdList;
                                        data.SeasonId = _seasonId;

                                        var isEventCompletedCheck = false;
                                        var statusText = global.getMatchedPropertyByProperty($scope.eventStatusDataSource1, "EventStatusId", data.EventStatusId, "EventStatusName");
                                        if (statusText === 'Completed' || statusText === "COMPLETED") {
                                            isEventCompletedCheck = true;
                                        } else {
                                            isEventCompletedCheck = false;
                                        }

                                        //Survey
                                        if (!data.SurveyId || data.HasSurvey !== true) {
                                            data.SurveyId = 0;
                                        }

                                        //location 
                                        if (_isCoach) {
                                            data.Location = null;
                                        }
                                        // end location
                                        var recurrenceRule = data.RecurrenceRule;
                                        if (recurrenceRule !== "" && recurrenceRule != undefined && (recurrenceRule.indexOf("UNTIL") > -1)) {

                                            var dt = moment.utc($(".k-recur-until .k-input").val(), "MM/DD/YYYY").format("YYYYMMDD");
                                            //var dt = recurrenceRule.substr(recurrenceRule.indexOf('UNTIL') + 6, 16);

                                            //var fd = dt.substring(0, 4) + "-" + dt.substring(4, 6) + "-" + dt.substring(6, 8) + dt.substring(8, 11) + ':' +
                                            //    dt.substring(11, 13) + ':' + dt.substring(13, 16);

                                            var fd = dt.substring(0, 4) + "-" + dt.substring(4, 6) + "-" + dt.substring(6, 8);

                                            var databb = moment(fd).format('MM-DD-YYYY').split('-'); // add/sub local time
                                            var dateStr = databb[2] + databb[0] + databb[1] + 'T235959Z';
                                            if (recurrenceRule.toString().lastIndexOf('UNTIL=') > -1) {
                                                recurrenceRule = spliceString(recurrenceRule.toString(), recurrenceRule.toString().lastIndexOf('UNTIL='), 22, 'UNTIL=' + dateStr);
                                            }
                                        }
                                        if (data.AllDayFlag) {
                                            data.StartDate = moment(data.StartDate).format("MM/DD/YYYY");
                                            data.EndDate = moment(data.EndDate).format("MM/DD/YYYY");
                                        }
                                        data.RecurrenceRule = recurrenceRule;

                                        //discount section
                                        data.DiscountIds = [];

                                        if ($scope._discountListPush && $scope._discountListPush.length > 0) {
                                            angular.forEach($scope._discountListPush, function (v, k) {
                                                if (v.DiscountId) {
                                                    data.DiscountIds.push(v.DiscountId);
                                                }
                                            });
                                        }

                                        // EventImage
                                        data.EventImage = '';
                                        data.EventImageRemove = false;

                                        //remove image case
                                        if (!$scope.eventImage && editEventDetails.EventImage) {
                                            data.EventImageRemove = true;
                                        }
                                        // add & update image case
                                        if ($scope.eventImage) {
                                            if ($scope.eventImage.indexOf('base64') > -1) {
                                                data.EventImage = $scope.eventImage.substring($scope.eventImage.indexOf('base64') + 7);
                                            }
                                        }

                                        // EventDocument
                                        if ($scope.evtDocRemove === true) {
                                            data.EventDocumentRemove = true;
                                        }

                                        //Clone event
                                        if (isCopyEventClick === true) {
                                            if (isAddInIndividualSeries) {
                                                data.ParentEventId = editEventDetails.ParentEventId || editEventDetails.EventMetaId;
                                            }
                                            else {
                                                data.CloneEventId = editEventDetails.EventMetaId;
                                            }

                                            data.EventDocument = "";
                                            data.EventDocumentRemove = ($scope.evtDocFiles && $scope.evtDocFiles.length) ? false : data.EventDocumentRemove;
                                        }
                                        else {
                                            data.CloneEventId = 0;
                                            data.ParentEventId = 0;
                                        }

                                        var $evtDoc = ($scope.evtDocFiles && $scope.evtDocFiles.length) ? $scope.evtDocFiles[0] : "";

                                        //Set PlayerCanExecute = false for tryout
                                        if ($scope.isTryoutFlag) {
                                            data.PlayerCanExecute = false;
                                        }

                                        //Reservation
                                        if (data.LocationId > 0 && $scope._selectedReservation && $scope._selectedReservation.ReservationId > 0) {
                                            data.ReservationId = $scope._selectedReservation.ReservationId;
                                        }

                                        if (!$scope.isReservationEnabled) {
                                            data.ReservationId = null;
                                        }
                                        data.CheckAttendance = $scope.evtModel.CheckAttendance;
                                        data.IsPublicEvent = $scope.PublicEventModel.IsPublicEvent;

                                        //var callUpdateAPI_old = function (notify) {
                                        //    DeleteRecurrenceEvent = 0;
                                        //    oldInvitees = [];
                                        //    var temp = [];
                                        //    if (data.EmailInvitees !== undefined && data.EmailInvitees !== null) {
                                        //        for (var i = 0; i < data.EmailInvitees.length; i++) {
                                        //            temp.push(data.EmailInvitees[i].text);
                                        //        }
                                        //        data.EmailInvitees = temp;
                                        //    }
                                        //    if (data.AllPlayerFlag) {
                                        //        if (data.Attendees === undefined || data.Attendees === null || data.Attendees.length === 0) {
                                        //            data.Attendees = [];
                                        //        }
                                        //        data.Attendees.push(allPlayerId);
                                        //    }
                                        //    if (data.AllDayFlag) {
                                        //        data.AllDayFlag = 1;
                                        //    }
                                        //    else {
                                        //        data.AllDayFlag = 0;
                                        //    }
                                        //    data.OwnerOrganizationId = _orgId;
                                        //    data.ActionType = 'UPDATE';
                                        //    data.SendNotify = notify;
                                        //    if (data.SignUpDueDate != null) {
                                        //        data.SignUpDueDate = moment(data.SignUpDueDate).format('YYYY-MM-DD') + "T23:59:59" + ".000Z";
                                        //    }
                                        //    //Case : When updating series after occurence exception had been created for the 1st time (issue).
                                        //    if (data.RecurrenceRule && editEventDetails.RecurrenceException && data.RecurrenceException === "") {
                                        //        data.RecurrenceException = editEventDetails.RecurrenceException;
                                        //    }
                                        //    API.post('/Scheduler/SaveProgramEvent', data).then(function (result) {
                                        //        try {
                                        //            if ($scope.callApiBySearchEventTitle) {
                                        //                $scope.callApiBySearchEventTitle = false;
                                        //                //GetEvenTitleList();
                                        //                $scope.scheduler.dataSource.read();
                                        //                scheduler.getEventListFilterByEventTitle($scope);
                                        //            }
                                        //            else {
                                        //                $scope.scheduler.dataSource.read();
                                        //            }
                                        //            $scope.importanceLevelVal = '';
                                        //            mobileShcedulerWindowClose();
                                        //            cProgramTemplateId = 0;
                                        //            $scope.showHideProgramType = false;
                                        //            isCopyEventClick = false;
                                        //            isNewInviteesAdd = false;
                                        //            newInviteeAddAndDetailChange = false;
                                        //            $scope._isEventImgaeRemove = false;
                                        //        } catch (e) {
                                        //            mobileShcedulerWindowClose();
                                        //            cProgramTemplateId = 0;
                                        //            $scope.showHideProgramType = false;
                                        //            //isCopyEventClick = false;
                                        //            isNewInviteesAdd = false;
                                        //            newInviteeAddAndDetailChange = false;
                                        //            $scope._isEventImgaeRemove = false;
                                        //        }
                                        //        //if (!$scope.isTabNMob) {
                                        //        //    if ($('#TestSchedularSlider').filter(':hidden') && global.openedSliderQue.length != 0) {
                                        //        //        $('#TestSchedularSliderBody').html('');
                                        //        //        global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                                        //        //    }
                                        //        //}
                                        //    });
                                        //};

                                        var callUpdateAPI = function (notify) {
                                            DeleteRecurrenceEvent = 0;
                                            oldInvitees = [];
                                            var temp = [];
                                            if (data.EmailInvitees !== undefined && data.EmailInvitees !== null) {
                                                for (var i = 0; i < data.EmailInvitees.length; i++) {
                                                    temp.push(data.EmailInvitees[i].text);
                                                }
                                                data.EmailInvitees = temp;
                                            }
                                            if (data.AllPlayerFlag) {
                                                if (data.Attendees === undefined || data.Attendees === null || data.Attendees.length === 0) {
                                                    data.Attendees = [];
                                                }
                                                data.Attendees.push(allPlayerId);
                                            }
                                            if (data.AllDayFlag) {
                                                data.AllDayFlag = 1;
                                            }
                                            else {
                                                data.AllDayFlag = 0;
                                            }
                                            data.OwnerOrganizationId = _orgId;
                                            data.ActionType = 'UPDATE';
                                            data.SendNotify = notify;
                                            if (data.SignUpDueDate != null) {
                                                data.SignUpDueDate = moment(data.SignUpDueDate).format('YYYY-MM-DD') + "T23:59:59" + ".000Z";
                                            }
                                            //Case : When updating series after occurence exception had been created for the 1st time (issue).
                                            if (data.RecurrenceRule && editEventDetails.RecurrenceException && data.RecurrenceException === "") {
                                                data.RecurrenceException = editEventDetails.RecurrenceException;
                                            }

                                            data.UpdateSeriesIndividual = (updateWholeSeriesIndividual === true) ? true : false;

                                            if (_isParent) {
                                                data.UserId = _selectedChildUserId;
                                            }

                                            if ($scope.selectedSeasionId > 0) {
                                                data.SeasonId = $scope.selectedSeasionId;
                                            }

                                            if (!data.OpponentTeamId || data.OpponentTeamId == '0' || data.OpponentTeamId == -1) {
                                                data.OpponentTeamId = null;
                                            }

                                            //Set ProductShortDescription & ProductShortName to null if event type is neither Products nor Services
                                            if (data.EventType !== "Products" && data.EventType !== "Services") {
                                                data.ProductShortDescription = null;
                                                data.ProductShortName = null;
                                            }

                                            var updateEventDetail = function () {
                                                commonBlock.start('Updating..');
                                                $scope.evtDocUpload[0] = $upload.upload({
                                                    url: apiURL + "/Scheduler/SaveProgramEvent_v3",
                                                    method: "POST",
                                                    data: { eventMeta: data },
                                                    file: $evtDoc
                                                }).success(function (data, status) {
                                                    commonBlock.stop();
                                                    $scope.selectedSeasionId = 0;
                                                    var config = {
                                                        ShowLoader: true,
                                                        LoaderText: "Updating..",
                                                        ShowSuccessMessage: true,
                                                        ShowErrorMessage: true,
                                                        DefaultSuccessMessage: "Updated successfully.."
                                                    };
                                                    global.apiSuccessHandler(data, status, "post", inform, config, "");

                                                    try {
                                                        if ($scope.callApiBySearchEventTitle) {
                                                            $scope.callApiBySearchEventTitle = false;
                                                            $scope.scheduler.dataSource.read();
                                                            scheduler.getEventListFilterByEventTitle($scope);
                                                        }
                                                        else {
                                                            $scope.scheduler.dataSource.read();
                                                        }
                                                        $scope.importanceLevelVal = '';
                                                    } catch (e) {
                                                        console.log(e);
                                                    }

                                                    $scope.importanceLevelVal = '';
                                                    if (filterByCondition.moduleName == "ProgramBuilder") {
                                                        $('.km-pane-wrapper').attr('style', 'display: none !important');
                                                    }
                                                    if (data && data.IsError === false) {
                                                        mobileShcedulerWindowClose();
                                                    }
                                                    cProgramTemplateId = 0;
                                                    $scope.showHideProgramType = false;
                                                    isCopyEventClick = false;
                                                    isNewInviteesAdd = false;
                                                    newInviteeAddAndDetailChange = false;
                                                    $scope.evtModel.CheckAttendance = false;
                                                    $scope.PublicEventModel.IsPublicEvent = false;

                                                }).error(function (data, status) {
                                                    commonBlock.stop();
                                                    global.apiErrorHandler(data, status, inform);
                                                });
                                            };

                                            if (updateWholeSeriesIndividual === true && !isCopyEventClick) {
                                                var extraData = {
                                                    eventImage: $scope.eventImage,
                                                    evtDocFilesLength: $scope.evtDocFiles ? $scope.evtDocFiles.length : 0,
                                                    evtDocRemove: $scope.evtDocRemove,
                                                    showHideProgramType: $scope.showHideProgramType
                                                };
                                                var changedFieldsArray = isEventDetailChanged(editEventDetails, data, extraData);
                                                if (changedFieldsArray.length) {
                                                    //alert("The following properties will be changed for all its individual series: \n" + changedFieldsArray.toString().split(",").join("\n"));
                                                    var seriesFieldsHtml = "<p>The following properties will be changed for all its individual series: </p><ul>";
                                                    for (var i = 0; i < changedFieldsArray.length; i++) {
                                                        seriesFieldsHtml += "<li>" + changedFieldsArray[i] + "</li>";
                                                    }
                                                    seriesFieldsHtml += "</ul>";
                                                    alertService.showDialog("Event properties changed", seriesFieldsHtml).then(function () { updateEventDetail(); });
                                                }
                                                else {
                                                    updateEventDetail();
                                                }
                                            }
                                            else {
                                                updateEventDetail();
                                            }
                                        };
                                        var isChaged = checkEventDataIsChanged(editEventDetails, data);
                                        if (isChaged) {
                                            if (DeleteRecurrenceEvent == 1) {
                                                var detailParams = {
                                                    EventMetaId: data.EventMetaId,
                                                    OwnerOrganizationId: _orgId,
                                                    UserTimezone: global.userTimezoneOffset,
                                                    OverrideByEventTimeZone: true,
                                                };
                                                API.getWithParams('/Scheduler/GetEventDetailById', detailParams).then(function (dataResult) {
                                                    if (dataResult.Invitees.length > 0 || dataResult.EmailInvitees.length > 0 || dataResult.EventCoaches.length > 0) {
                                                        schedulerdialogService.showDialog('Notification confirmation', 'Event detail have changed. Would you like to send Notification?')
                                                            .then(function (customNotificationMessage) {
                                                                data.CustomNotificationMessage = customNotificationMessage;
                                                                callUpdateAPI(true);
                                                            }, function (res) {
                                                                callUpdateAPI(false);
                                                            });
                                                    } else {
                                                        callUpdateAPI(false);
                                                    }
                                                });
                                            } else {
                                                //  isEventCompletedCheck = false;
                                                if (isEventCompletedCheck != true && !_isPlayer) {
                                                    var dialogMsg = "";
                                                    if (isNewInviteesAdd) {
                                                        dialogMsg = "Event detail have changed. Would you like to send notification for new Invitees?";
                                                    } else {
                                                        dialogMsg = "Event detail have changed. Would you like to send Notification?";
                                                    }
                                                    if (newInviteeAddAndDetailChange) {
                                                        dialogMsg = "Event detail have changed. Would you like to send Notification?";
                                                    }
                                                    if (isCopyEventClick) {
                                                        dialogMsg = 'Would you like to send Notification?';
                                                    }
                                                    schedulerdialogService
                                                        .showDialog('Notification confirmation', dialogMsg)
                                                        .then(function (customNotificationMessage) {
                                                            data.CustomNotificationMessage = customNotificationMessage;
                                                            callUpdateAPI(true && tempNotify);
                                                        }, function (res) {
                                                            callUpdateAPI(false);
                                                        });
                                                } else {
                                                    callUpdateAPI(false);
                                                }
                                            }
                                        }
                                        else {
                                            callUpdateAPI(false);
                                        }
                                    }
                                },
                                create: {
                                    url: function (data) {
                                        //commonBlock.start();
                                        //$('.block-ui-overlay').css({ 'position': 'fixed' });
                                        var dt;
                                        var temp = [];
                                        if (data.EmailInvitees && data.EmailInvitees.length > 0) {
                                            for (var i = 0; i < data.EmailInvitees.length; i++) {
                                                temp.push(data.EmailInvitees[i].text);
                                            }
                                        }
                                        data.UserTimezone = global.userTimezoneOffset;
                                        if (data.AllDayFlag) {
                                            data.AllDayFlag = 1;
                                        }
                                        else {
                                            data.AllDayFlag = 0;
                                        }
                                        data.EmailInvitees = temp;
                                        data.ProgramTemplateId = $scope.programTemplateId;
                                        data.OwnerOrganizationId = _orgId;
                                        data.ActionType = 'ADD';
                                        //data.EventTimeZone = global.userTimezoneOffset;// userTimezone;
                                        data.Attendees = $scope.attendeesIdList;
                                        if (data.AllPlayerFlag) {
                                            if (data.Attendees === undefined || data.Attendees === null || data.Attendees.length === 0) {
                                                data.Attendees = [];
                                            }
                                            data.Attendees.push(allPlayerId);
                                        }
                                        if (filterByCondition.defaultEventtypeVal != 0) {
                                            data.EventTypeId = filterByCondition.defaultEventtypeVal;
                                        }
                                        //data.SignUpDueDate = moment(data.SignUpDueDate).format('YYYY-MM-DD') + "T23:59:59" + ".000Z";
                                        if (data.RecurrenceID && data.RecurrenceID !== '0') {
                                            data.RecurrenceRule = null;
                                        }
                                        else {
                                            var recurrenceRule = data.RecurrenceRule;
                                            if (recurrenceRule != "" && recurrenceRule != undefined && (recurrenceRule.indexOf("UNTIL") > -1)) {

                                                //take displayed end on date - recurrenceRule binding fix
                                                var dt = moment.utc($(".k-recur-until .k-input").val(), "MM/DD/YYYY").format("YYYYMMDD");
                                                //var dt = recurrenceRule.substr(recurrenceRule.indexOf('UNTIL') + 6, 16);

                                                //var fd = dt.substring(0, 4) + "-" + dt.substring(4, 6) + "-" + dt.substring(6, 8) + dt.substring(8, 11) + ':' +
                                                //    dt.substring(11, 13) + ':' + dt.substring(13, 16);

                                                var fd = dt.substring(0, 4) + "-" + dt.substring(4, 6) + "-" + dt.substring(6, 8);

                                                var databb = moment(fd).format('MM-DD-YYYY').split('-');
                                                var dateStr = databb[2] + databb[0] + databb[1] + 'T235959Z';
                                                if (recurrenceRule.toString().lastIndexOf('UNTIL=') > -1) {
                                                    recurrenceRule = spliceString(recurrenceRule.toString(), recurrenceRule.toString().lastIndexOf('UNTIL='), 22, 'UNTIL=' + dateStr);
                                                }
                                            }
                                            data.RecurrenceRule = recurrenceRule;
                                        }
                                        if ($scope.calendarModuleName === 'TRYOUT') {
                                            data.IsTryOut = true;
                                        }
                                        data.SeasonId = _seasonId;
                                        if (_isCoach) {
                                            data.Location = null;
                                        }
                                        if (data.AllDayFlag) {
                                            data.StartDate = moment(data.StartDate).format("MM/DD/YYYY");
                                            data.EndDate = moment(data.EndDate).format("MM/DD/YYYY");
                                        }

                                        //Survey
                                        if (!data.SurveyId || data.HasSurvey !== true) {
                                            data.SurveyId = 0;
                                        }

                                        //discount section
                                        data.DiscountIds = [];
                                        angular.forEach($scope._discountListPush, function (v, k) {
                                            data.DiscountIds.push(v.DiscountId);
                                        });

                                        // EventImage
                                        data.EventImage = '';
                                        data.EventImageRemove = false;
                                        //remove image case
                                        if (!$scope.eventImage && editEventDetails.EventImage) {
                                            data.EventImageRemove = true;
                                        }
                                        // add & update image case
                                        if ($scope.eventImage) {
                                            if ($scope.eventImage.indexOf('base64') > -1) {
                                                data.EventImage = $scope.eventImage.substring($scope.eventImage.indexOf('base64') + 7);
                                            }
                                        }

                                        // EventDocument
                                        if ($scope.evtDocRemove === true) {
                                            $scope.evtDocFiles = [];
                                            data.EventDocumentRemove = true;
                                        }
                                        var $evtDoc = ($scope.evtDocFiles && $scope.evtDocFiles.length) ? $scope.evtDocFiles[0] : "";

                                        //Set PlayerCanExecute = false for tryout
                                        if ($scope.isTryoutFlag) {
                                            data.PlayerCanExecute = false;
                                        }

                                        //Reservation
                                        if (data.LocationId > 0 && $scope._selectedReservation && $scope._selectedReservation.ReservationId > 0) {
                                            data.ReservationId = $scope._selectedReservation.ReservationId;
                                        }

                                        if (!$scope.isReservationEnabled) {
                                            data.ReservationId = null;
                                        }

                                        //assign event rec dates
                                        if ($scope.RecurrenceEventDate && $scope.RecurrenceEventDate.length) {
                                            data.EventRecurrenceDates = $scope.RecurrenceEventDate;
                                        }
                                        else {
                                            data.EventRecurrenceDates = [];
                                        }

                                        data.CheckAttendance = $scope.evtModel.CheckAttendance;
                                        data.IsPublicEvent = $scope.PublicEventModel.IsPublicEvent;

                                        var callUpdateAPI_old = function (notify) {
                                            data.SendNotify = notify;
                                            API.post('/Scheduler/SaveProgramEvent', data).then(function (result) {
                                                $scope.scheduler.dataSource.read();
                                                $scope.importanceLevelVal = '';
                                                if (filterByCondition.moduleName == "ProgramBuilder") {
                                                    $('.km-pane-wrapper').attr('style', 'display: none !important');
                                                }
                                                mobileShcedulerWindowClose();
                                                //if (!$scope.isTabNMob) {
                                                //    if ($('#TestSchedularSlider').filter(':hidden') && global.openedSliderQue.length != 0) {
                                                //        $('#TestSchedularSliderBody').html('');
                                                //        global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                                                //    }
                                                //}
                                                cProgramTemplateId = 0;
                                                $scope.showHideProgramType = false;
                                            });
                                        };

                                        var callUpdateAPI = function (notify) {
                                            data.SendNotify = notify;

                                            commonBlock.start('Updating..');
                                            if (_isParent) {
                                                data.UserId = _selectedChildUserId;
                                            }
                                            if (!data.OpponentTeamId || data.OpponentTeamId == '0' || data.OpponentTeamId == -1) {
                                                data.OpponentTeamId = null;
                                            }


                                            $scope.evtDocUpload[0] = $upload.upload({
                                                url: apiURL + "/Scheduler/SaveProgramEvent_v3",
                                                method: "POST",
                                                data: { eventMeta: data },
                                                file: $evtDoc
                                            }).success(function (data, status) {
                                                
                                                commonBlock.stop();
                                                var config = {
                                                    ShowLoader: true,
                                                    LoaderText: "Updating..",
                                                    ShowSuccessMessage: true,
                                                    ShowErrorMessage: true,
                                                    DefaultSuccessMessage: "Updated successfully.."
                                                }
                                                global.apiSuccessHandler(data, status, "post", inform, config, "");

                                                $scope.scheduler.dataSource.read();
                                                $scope.importanceLevelVal = '';
                                                if (filterByCondition.moduleName == "ProgramBuilder") {
                                                    $('.km-pane-wrapper').attr('style', 'display: none !important');
                                                }

                                                // mobileShcedulerWindowClose();

                                                if (data && data.IsError === false) {
                                                    mobileShcedulerWindowClose();
                                                }

                                                cProgramTemplateId = 0;
                                                $scope.showHideProgramType = false;
                                                $scope.evtModel.CheckAttendance = false;
                                                $scope.PublicEventModel.IsPublicEvent = false;

                                            }).error(function (data, status) {
                                                commonBlock.stop();
                                                global.apiErrorHandler(data, status, inform);

                                            });
                                        };

                                        if (data.Attendees && data.Attendees.length > 0 || data.IsOrganizationEvent || data.IsTeamEvent || data.EmailInvitees && data.EmailInvitees.length > 0 || data.EventCoaches && data.EventCoaches.length > 0) {
                                            schedulerdialogService
                                                .showDialog('Notification confirmation', 'Would you like to send Notification?')
                                                .then(function (customNotificationMessage) {
                                                    data.CustomNotificationMessage = customNotificationMessage;
                                                    callUpdateAPI(true);
                                                }, function (res) {
                                                    callUpdateAPI(false);
                                                });
                                        }
                                        else {
                                            callUpdateAPI(false);
                                        }
                                    },
                                    complete: function (data) {
                                        try {
                                            mobileShcedulerWindowClose();
                                            $scope.scheduler.dataSource.read();
                                        } catch (e) { mobileShcedulerWindowClose(); }
                                    }
                                },
                                destroy: {
                                    url: function (data) {
                                        if (data.RecurrenceException == "" || data.RecurrenceException == null) {
                                            data.EventMetaId = deleteID;
                                        }

                                        var callDeleteAPI = function (notify) {
                                            DeleteRecurrenceEvent = 0;
                                            API.delete("/Scheduler/DeleteEventEvaluations/" + data.EventMetaId + "/" + notify + "/" + unSubscribeFlage + "/" + deleteAllIndividualEvents).then(function (result) {
                                                isOpenDeleteConfirmDialog = false;
                                                try {
                                                    $scope.scheduler.dataSource.read();
                                                } catch (e) { }
                                            });
                                        };
                                        if (unSubscribeFlage && checkDestroyCondition == true && data.EventMetaId != 0) {
                                            callDeleteAPI(false);
                                        }
                                        else {
                                            if (checkDestroyCondition == true && data.EventMetaId != 0) {
                                                if (data.HasInvitees) {
                                                    schedulerdialogService.showDialog('Notification confirmation', 'Would you like to send the deleted event\'s Notification?')
                                                        .then(function (customNotificationMessage) {
                                                            data.CustomNotificationMessage = customNotificationMessage;
                                                            callDeleteAPI(true);
                                                        }, function (res) {
                                                            callDeleteAPI(false);
                                                        });
                                                } else {
                                                    //this confirmation dialog for agenda view 
                                                    if (!isOpenDeleteConfirmDialog) {
                                                        //delete called from event detail                                                    
                                                        dialogService.showDialog('Delete Event Confirmation', 'Do you want to delete this event "' + data.EventTitle + '"?', data.IsSeriesIndividual)
                                                            .then(function (res) {
                                                                isOpenDeleteConfirmDialog = true;
                                                                if (res === true) {
                                                                    deleteAllIndividualEvents = true;
                                                                }
                                                                else {
                                                                    deleteAllIndividualEvents = false;
                                                                }
                                                                callDeleteAPI(false);
                                                            }, function () {
                                                                try {
                                                                    $scope.scheduler.dataSource.read();
                                                                } catch (e) {
                                                                    console.log(e);
                                                                }
                                                            });
                                                    } else {
                                                        //delete called from event list
                                                        callDeleteAPI(false);
                                                    }
                                                }
                                            }
                                            checkDestroyCondition = false;
                                            mobileShcedulerWindowClose();
                                        }
                                    }
                                },
                                parameterMap: function (options, operation) {
                                    var popupheight = $(window).height() - 180 + 'px';
                                    $scope.popupWraperForTryout = popupheight;
                                    var scheduler = $("#scheduler").data("kendoScheduler");
                                    
                                    if (scheduler.viewName() === 'day' || scheduler.viewName() === 'week') {
                                        $("#allDayBtnHideShowId").show();
                                        $scope.toggleText = 'Hide All Day Event';
                                    } else {
                                        $("#allDayBtnHideShowId").hide();
                                        $scope.toggleText = 'Show All Day Event';
                                    }


                                    if (typeof scheduler == "undefined" || scheduler == null || scheduler == '') {
                                        location.reload();
                                        return;
                                    }

                                    if (scheduler.viewName() === "coach") {
                                        $scope._filterParamObj.isCoachView = true;
                                        var endDate = new Date(new Date(scheduler.view().endDate()));
                                        endDate.setDate(endDate.getDate() + 1);
                                        return {
                                            CoachIds: $scope._filterParamObj.CoachIds ? $scope._filterParamObj.CoachIds.toString() : "",
                                            StartDate: moment(scheduler.view().startDate()).format("MM/DD/YYYY"),
                                            EndDate: moment(endDate).format("MM/DD/YYYY"),
                                            OrganizationId: _orgId,
                                            TimezoneIdentifier: global.userTimezoneOffset,
                                            SeasonIds: _seasonId ? _seasonId.toString() : '',
                                            EventCoachOnly: $scope._filterParamObj.eventCoachOnlyFlag || false,
                                        };
                                    }
                                    else {
                                        if ($scope._filterParamObj) {
                                            $scope._filterParamObj.isCoachView = false;
                                        }
                                    }

                                    var oneDay = 24 * 60 * 60 * 1000;
                                    var isMyAgenda = false;
                                    var filterByEvaluation = null;
                                    //var sDate = scheduler.view().endDate().getTime();
                                    //var eDate = scheduler.view().startDate().getTime();
                                    //var totalDays = Math.round(Math.abs((eDate - sDate) / (oneDay)));
                                    if (filterByCondition.moduleName == "PerformanceCenter" || (filterByCondition.moduleName === "Scheduler" && scheduler.viewName() === "agenda")) {
                                        isMyAgenda = true;
                                    }

                                    var filterProgramType = '';
                                    if (filterByCondition.moduleName !== "ProgramBuilder") {
                                        if (operation === "read") {



                                            commonBlock.start('Loading...');
                                            searchCount = 1;
                                            var filterByEventTypeName = '';//
                                            if (filterByCondition.moduleName == "Game") {
                                                //filterByEventTypeName = filterByCondition.moduleName;
                                                filterByEventTypeName = "game,tournament";
                                                var d = moment(scheduler.view().startDate().toString()).format('MM/DD/YYYY');
                                                ServicesForScheduleDate.setStartDate(d);
                                                // var result = ServicesForScheduleDate.getStartDate();                                      
                                                //  sdateForAgendaView: result;
                                            };
                                            if (filterByCondition.moduleName == "TryOut") {
                                                var d = moment(scheduler.view().startDate().toString()).format('MM/DD/YYYY');
                                                ServicesForScheduleDate.setStartDate(d);
                                                filterByEvaluation = true;
                                                filterProgramType = "TRYOUT,EVALUATION";
                                            }
                                            var enddate = new Date(new Date(scheduler.view().endDate()));
                                            enddate.setDate(enddate.getDate() + 1);

                                            var filterTeamIds = "";
                                            if ($scope._filterParamObj.seasonTeamIds && $scope._filterParamObj.seasonTeamIds.length) {
                                                filterTeamIds = $scope._filterParamObj.seasonTeamIds.toString();
                                            }

                                            if (filterByCondition.eventFilter) {
                                                return {
                                                    filterByPersonalEvent: $scope._filterParamObj.filterBypersonal,
                                                    filterBySignUpRequired: $scope._filterParamObj.filterBySingupRequired,
                                                    filterByPaidOrFree: $scope._filterParamObj.filterByPaid,
                                                    filterByEventStatus: $scope._filterParamObj.eventStatusId,
                                                    filterByEventType: $scope._filterParamObj.eventTypeId,
                                                    selectedTeam: $scope._filterParamObj.seasonTeamId,
                                                    SeasonTeamIds: filterTeamIds,
                                                    filterByStartDate: moment(scheduler.view().startDate()).format("MM/DD/YYYY"),//scheduler.view().startDate(),
                                                    filterByEndDate: moment(enddate).format("MM/DD/YYYY"),//enddate,
                                                    SignedupEventOnly: $scope._filterParamObj.filterBySignedupEventOnly,
                                                    OrgId: _orgId,
                                                    UserTimezone: global.userTimezoneOffset,
                                                    IsMyAgenda: isMyAgenda,
                                                    ProgramType: filterProgramType,
                                                    SeasonIds: _seasonId ? _seasonId.toString() : '',
                                                    SportsId: (_isParent) ? _selectedChildSprotsId : _sportsID,
                                                    UserId: (_isParent) ? _selectedChildUserId : 0
                                                };
                                            }
                                            else {
                                                return {
                                                    filterByStartDate: moment(scheduler.view().startDate()).format("MM/DD/YYYY"),//scheduler.view().startDate(),
                                                    filterByEndDate: moment(enddate).format("MM/DD/YYYY"),//enddate,
                                                    OrgId: _orgId,
                                                    UserTimezone: global.userTimezoneOffset,
                                                    filterByEvaluation: filterByEvaluation,
                                                    filterByEventTypeName: filterByEventTypeName,
                                                    IsMyAgenda: isMyAgenda,
                                                    ProgramType: filterProgramType,
                                                    selectedTeam: $scope._filterParamObj.seasonTeamId,
                                                    SeasonTeamIds: filterTeamIds,
                                                    SeasonIds: _seasonId ? _seasonId.toString() : '',
                                                    SportsId: (_isParent) ? _selectedChildSprotsId : _sportsID,
                                                    UserId: (_isParent) ? _selectedChildUserId : 0
                                                };
                                            }
                                        }
                                    }
                                }
                            },
                            serverFiltering: true,
                            schema: {
                                model: {
                                    id: "eventMetaId",
                                    fields: {
                                        userId: { from: "UserId", type: "number", defaultValue: 0 },
                                        actionType: { from: "ActionType", defaultValue: "" },
                                        eventMetaId: { from: "EventMetaId", type: "number", defaultValue: 0 },
                                        title: { from: "EventTitle", defaultValue: "", validation: { required: true } },
                                        eventTimezone: { from: "EventTimeZone", defaultValue: "" },
                                        //endTimezone: { from: "EventTimeZone", defaultValue: "" },
                                        ownerOrganizationId: { from: "OwnerOrganizationId", type: "number", defaultValue: 0 },
                                        eventTypeId: { from: "EventTypeId" },
                                        programTypeCode: { from: "ProgramTypeCode" },
                                        programTemplateId: { from: "ProgramTemplateId" },
                                        isAllDay: { type: "boolean", from: "AllDayFlag", defaultValue: false },
                                        start: { type: "date", from: "StartDate" },
                                        end: { type: "date", from: "EndDate" },
                                        startDate: { type: "date", from: "StartDate", defaultValue: moment(newEndDate.toString()).format('MM/DD/YYYY h:mm A') },
                                        endDate: { type: "date", from: "EndDate", defaultValue: moment(newEndDate.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A') },
                                        isTeamEvent: { type: "boolean", from: "IsTeamEvent", defaultValue: false },
                                        seasonTeamId: { type: "number", from: "SeasonTeamId", defaultValue: 0 },

                                        eventStatusId: { from: "EventStatusId", type: "number" },
                                        location: { from: "Location", defaultValue: '' },
                                        description: { from: "Description", defaultValue: '' },
                                        checkAttendance: { type: "boolean", from: "CheckAttendance" },
                                        productShortName: { from: "ProductShortName", defaultValue: '' },
                                        productShortDescription: { from: "ProductShortDescription", defaultValue: '' },

                                        ownerUserID: { from: "OwnerUserID", defaultValue: 0 },
                                        recurrenceId: { from: "RecurrenceID" },
                                        recurrenceRule: { from: "RecurrenceRule", type: "data" },
                                        recurrenceException: { from: "RecurrenceException" },
                                        remarks: { from: "Remarks", defaultValue: "" },
                                        isSignUpRequired: { type: "boolean", from: "IsSignUpRequired", defaultValue: true },
                                        signUpDueDate: { type: "date", from: "SignUpDueDate", defaultValue: null },
                                        isPublicEvent: { type: "boolean", from: "IsPublicEvent", defaultValue: false },
                                        isPublished: { type: "boolean", from: "IsPublished", defaultValue: false },
                                        publishedDate: { type: "date", from: "PublishedDate", defaultValue: '' },
                                        feeAmount: { from: "FeeAmount", defaultValue: 0.0 },
                                        visibilityFlag: { type: "boolean", from: "VisibilityFlag", defaultValue: true },
                                        maxMemberAllowed: { type: "number", from: "MaxMemberAllowed", defaultValue: 100 },
                                        isOrganizationEvent: { type: "boolean", from: "IsOrganizationEvent", defaultValue: false },
                                        waitingListAllowed: { type: "boolean", from: "WaitingListAllowed", defaultValue: true },
                                        coachPaysForEvent: { type: "boolean", from: "CoachPaysForEvent", defaultValue: '' }, //Added for Coach fee flag
                                        disableCashCheck: { type: "boolean", from: "DisableCashCheck", defaultValue: '' }, //Disable cash check payment for user

                                        reminderTime: { type: "number", from: "ReminderTime", nullable: true },
                                        attendees: { from: "Attendees" },
                                        eventCoaches: { from: "EventCoaches" },
                                        emailInvitees: { from: "EmailInvitees" },
                                        invitees: { from: "Invitees", defaultValue: [] },
                                        opponent: { from: "Opponent" },
                                        opponentTeamId: { type: "number", from: "OpponentTeamId", defaultValue: 0 },
                                        opponentTeamGameRosterId: { type: "number", from: "OpponentTeamGameRosterId", defaultValue: 0 },

                                        color: { from: "Color", defaultValue: '' },
                                        allowAddEdit: { type: "boolean", from: "AllowAddEdit", defaultValue: false },
                                        ageGroupId: { from: "AgeGroupId", defaultValue: 0 },
                                        sendNotify: { type: "boolean", from: "SendNotify", defaultValue: false },
                                        joinedCount: { type: "number", from: "JoinedCount" },
                                        isCopyEvent: { type: "boolean", from: "IsCopyEvent", defaultValue: false }, // Used for creating series individual events
                                        isPrivate: { type: "boolean", from: "IsPrivate", defaultValue: false },
                                        importanceLevel: { from: "ImportanceLevel", defaultValue: "" },
                                        isGameRoster: { from: "IsGameRoster", defaultValue: false },
                                        isRosterApproved: { from: "ISRosterApproved", defaultValue: false },
                                        allPlayerFlag: { from: "AllPlayerFlag", defaultValue: false },
                                        eventStatusName: { from: "EventStatusName", defaultValue: "" },
                                        isTryOut: { from: 'IsTryOut', defaultValue: false },
                                        programTemplateName: { from: 'ProgramTemplateName', defaultValue: '' },
                                        customNotificationMessage: { from: 'CustomNotificationMessage', defaultValue: '' },
                                        selectedSeasionId: { from: 'SelectedSeasionId', defaultValue: '' },
                                        createdOn: { from: 'CreatedOn', defaultValue: '' },
                                        createdBy: { from: 'CreatedBy', defaultValue: null },
                                        lastUpdatedOn: { from: 'LastUpdatedOn', defaultValue: '' },
                                        lastUpdatedBy: { from: 'LastUpdatedBy', defaultValue: null },
                                        teamRosterStatus: { from: 'TeamRosterStatus', defaultValue: '' },
                                        surveyId: { type: "number", from: "SurveyId", defaultValue: 0 },
                                        surveyStatus: { type: "boolean", from: "SurveyStatus", defaultValue: false },
                                        hasSurvey: { type: "boolean", from: "HasSurvey", defaultValue: false },
                                        tournamentUrl: { from: 'TournamentUrl', defaultValue: '' },
                                        offeredSeasonId: { type: "number", from: 'OfferedSeasonId', defaultValue: 0 },
                                        offeredSeasonTeamId: { type: "number", from: "OfferedSeasonTeamId", defaultValue: 0 },
                                        locationId: { type: "number", from: "LocationId", defaultValue: 0 },
                                        userTimezone: { from: "UserTimezone", defaultValue: global.userTimezoneOffset },
                                        hasInvitees: { type: "boolean", from: "HasInvitees", defaultValue: true },
                                        creditCardFeesByInvitee: { type: "boolean", from: "CreditCardFeesByInvitee", defaultValue: true },
                                        transactionFeesByInvitee: { type: "boolean", from: "TransactionFeesByInvitee", defaultValue: true },
                                        singleFeeForGroupEvent: { type: "boolean", from: "SingleFeeForGroupEvent", defaultValue: false },
                                        discountIds: { from: "DiscountIds", defaultValue: [] },
                                        discountList: { from: "DiscountList", defaultValue: [] },
                                        discountAmount: { from: "DiscountAmount", defaultValue: 0 },
                                        eventImage: { from: "EventImage", defaultValue: "" },
                                        eventImageRemove: { from: "EventImageRemove", defaultValue: false },
                                        playerCanExecute: { type: "boolean", from: "PlayerCanExecute", defaultValue: false },
                                        isSeriesIndividual: { type: "boolean", from: "IsSeriesIndividual", defaultValue: false },
                                        addNewInviteesInAllIndividualEvents: { type: "boolean", from: "AddNewInviteesInAllIndividualEvents", defaultValue: false },
                                        eventDocument: { from: "EventDocument", defaultValue: "" },
                                        eventDocumentRemove: { from: "EventDocumentRemove", type: "boolean", defaulValue: false },
                                        eventDocumentName: { from: "EventDocumentName", defaultValue: "" },
                                        eventList: { from: "EventList", defaulValue: [] },
                                        cloneEventId: { type: "number", from: "CloneEventId", defaultValue: 0 },
                                        updateSeriesIndividual: { type: "boolean", from: "UpdateSeriesIndividual", defaultValue: false },
                                        reservationId: { type: "number", from: "ReservationId", defaultValue: null, nullable: true },
                                        coachId: { type: "number", from: "CoachId", defaultValue: null, nullable: true },
                                        signupedCount: { type: "number", from: "SignupedCount", defaultValue: 0, nullable: true }

                                    }
                                }
                            }
                        },
                        add: function (e) {

                            //warn if no season for coach
                            if (_isCoach) {
                                if (!_seasonId || _seasonId === '0') {
                                    var noSeasonHtml = "No active season found. If you are an administrator you can setup a season in [Org Management & Setup > Seasons]."
                                    alertService.showDialog("Warning", noSeasonHtml);
                                    e.preventDefault();
                                    return;
                                }
                            }

                            var schedulerVarForView = $("#scheduler").data("kendoScheduler");
                            if (filterByCondition.moduleName !== "ProgramBuilder") {
                                $scope.programTemplateName = '';
                            }
                            if (_isCoach) {
                                $scope.location.ItemLocations = [];
                            }
                            $scope.invitessListPush = [];
                            $scope.orginalInviteesNameList = [];
                            $scope.attendeesIdList = [];
                            if (localStorage._OrgTimezone) {
                                e.event.eventTimezone = localStorage._OrgTimezone;
                            }
                            //updateWholeSeriesIndividual = false;

                            //Reservation
                            $(".my-rev-chk").prop("checked", false);
                            $scope._selectedReservation = null;

                            mobilSchedulerWindowOpen(e.event.allowAddEdit); // change mahesh
                            //// change into slider hack
                            //if (!$scope.isTabNMob) {
                            //    setTimeout(function () {
                            //        $('#TestSchedularSliderBody').html('');
                            //        global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                            //        $('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#TestSchedularSliderBody');
                            //        $('.k-overlay + .k-widget.k-window').detach();
                            //        $('.k-overlay').detach();
                            //    }, 1000);
                            //}
                            //end window op up
                            $scope.addNewEvent = true;
                            $scope.isProgramExecuteEnabled = false;
                            $scope.showHideProgramType = false;
                            //$scope.isEventServiceOrProductType = false;
                            $scope.isTryoutEvent = false;
                            $scope.isTryoutFlag = false; // flag for filtering tryout related fields => OfferedSeasonTeamId, TryoutNonMembers
                            $scope.hitterHandicapFlag = false;
                            checkDestroyCondition = false;
                            e.event.programTemplateId = $scope.testId;
                            e.event.isAllDay = false;
                            isCopyEventClick = false;
                            $scope.evtModel.CheckAttendance = false;
                            $scope.PublicEventModel.IsPublicEvent = false;

                            //PlayerCanExecute = true by default
                            e.event.playerCanExecute = true;

                            if (PermissionService.hasPermission("EventReminder")) {
                                e.event.reminderTime = 120;
                            }
                            else {
                                e.event.reminderTime = null;
                            }

                            $scope._discountListPush = [];
                            $scope.orginalDiscountList = [];

                            // event image
                            $scope.croppedEventImg = { EventImg: '' };
                            $scope.selectedEventImg = '';
                            $scope.eventImage = "";

                            /*Event Doc*/
                            $scope.evtDocUpload = [];
                            $scope.evtDocFiles = [];
                            $scope.evtDocRemove = false;

                            /*Individual group events*/
                            $scope._selectedGroupEvents = [];
                            $scope.groupEventFee = 0.00;

                            //$("#createIndicidualEventwrp").hide();
                            if (checButtonClick) {
                                e.event.startDate = moment(e.event.start.toString()).format('MM/DD/YYYY 08:00 A');
                                e.event.endDate = moment(e.event.startDate.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
                                if (schedulerVarForView._selectedViewName === 'day' || schedulerVarForView._selectedViewName === 'week') {
                                    e.event.startDate = moment(e.event.start.toString()).format('MM/DD/YYYY h:mm A');
                                    e.event.endDate = moment(e.event.end.toString()).format('MM/DD/YYYY h:mm A');
                                }
                                //e.event.signUpDueDate = moment(e.event.end).format('MM/DD/YYYY');// e.event.end;
                                try {
                                    $scope.$apply();
                                } catch (e) {
                                    console.log(e);
                                }
                                e.event.isAllDay = false;
                                var today = new Date(),
                                    firstDate = today.setHours(0, 0, 0, 0),
                                    prevDate = new Date(e.event.start),
                                    secondDate = prevDate.setHours(0, 0, 0, 0);
                                //Check Time
                                var defaultEventTime = "0" + e.event.start.getHours() + ":0" + e.event.start.getMinutes() + ":0" + e.event.start.getSeconds();
                                if (e.event.start.getHours() != 0 && defaultEventTime != "08:00:00") {
                                    secondDate = e.event.start;
                                    firstDate = new Date();
                                }
                            }

                            e.event.addNewInviteesInAllIndividualEvents = false;
                            //e.event.isCopyEvent = true;

                            if ($scope.eventTypeDataSource1 && $scope.eventTypeDataSource1.length > 0) {
                                e.event.eventTypeId = $scope.eventTypeDataSource1[0].EventTypeId;
                            }

                            if (filterByCondition.moduleName != "ProgramBuilder" && filterByCondition.moduleName != "TryOut") {
                                if ($scope.programTypeList && $scope.programTypeList.length > 0) {
                                    e.event.programTypeCode = $scope.programTypeList[0].ProgramTypeCode;
                                }
                            }

                            if (filterByCondition.moduleName == "Game") {
                                e.event.isTeamEvent = true;
                                e.event.isSignUpRequired = false;
                                var eventTypeList = $scope.eventTypeDataSource1;
                                e.event.eventTypeId = global.getMatchedPropertyByProperty(eventTypeList, "LookUpName", "game", "EventTypeId");
                            }


                            if (filterByCondition.moduleName == "TryOut") {
                                e.event.programTypeCode = "TRYOUT";
                                $scope.showHideProgramType = true;
                            }

                            if (filterByCondition.moduleName == "PROGRAMEVALUATION") {
                                $scope.showHideProgramType = true;
                            }

                            if (filterByCondition.moduleName == "ProgramBuilder") {
                                if ($scope.eventTypeListPreLoaded && $scope.eventTypeListPreLoaded.length > 0) {
                                    e.event.eventTypeId = global.getMatchedPropertyByProperty($scope.eventTypeListPreLoaded, "LookUpName", "program", "EventTypeId");
                                }
                                $scope.showHideProgramType = true;
                                if (e.event.programTypeCode == 'TRYOUT') {
                                    $scope.isTryoutFlag = true;
                                }
                            }

                            if (filterByCondition.moduleName !== "ProgramBuilder") {
                                $scope.programTemplateId = '';
                            }
                            e.event.isCopyEvent = true;

                            //default payment settings for org coach
                            if (paymetSetting) {
                                e.event.creditCardFeesByInvitee = paymetSetting.CreditCardFeesByInvitee;
                                e.event.transactionFeesByInvitee = paymetSetting.TransactionFeesByInvitee;
                            }
                        },
                        addEvent: function (item, e) {

                            $("#createIndicidualEventwrp").hide();
                            checButtonClick = false;
                            if (item.ActionType == 'NewAdd') {
                                $scope.addNewEvent = true;
                                $scope.scheduler.addEvent({});
                            }
                            else if (item.ActionType == 'NewAddProgram' && item.Data !== undefined) {
                                $scope.addNewEvent = true;
                                $scope.scheduler.addEvent({
                                    eventTypeId: item.Data.EventTypeId
                                });
                            }
                            else if (item.ActionType == 'EditEvent' && item.Data !== undefined) {
                                recurrenceRuleAdd = item.Data.RecurrenceRule;
                                editEventBySearchEventTitle = true;
                                $scope.scheduler.addEvent(
                                    {
                                        recurrenceRule: item.Data.RecurrenceRule,
                                        eventMetaId: item.Data.EventMetaId,
                                        eventTypeId: item.Data.EventTypeId,
                                        eventStatusId: item.Data.EventStatusId,
                                        start: new Date(item.Data.StartDate.toString()),
                                        end: new Date(item.Data.EndDate.toString()),
                                        title: item.Data.EventTitle,
                                        allowAddEdit: item.Data.AllowAddEdit,
                                        recurrenceId: item.Data.RecurrenceId,
                                        recurrenceException: item.Data.RecurrenceException
                                    });
                            }
                            else if (item.ActionType == 'PBScheduler' && item.Data !== undefined) {

                                editEventBySearchEventTitle = false;
                                $scope.testId = item.Data.PBTemplateId;
                                $scope.programTemplateDataSource = scheduler.getProgramTemplate(item.Data.ProgramTypeId, item.Data.AgeLevelId);
                                var AgeGroupName = '';
                                if (item.Data.AgeLevelName != null && item.Data.PBTemplateName !== null) {
                                    AgeGroupName = "(" + item.Data.AgeLevelName + ")";
                                }
                                if (item.Data.PBTemplateName !== null) {
                                    $scope.programTemplateName = item.Data.PBTemplateName + AgeGroupName;
                                }
                                $scope.programTemplateId = item.Data.PBTemplateId;
                                $scope.scheduler.addEvent(
                                    {
                                        eventMetaId: 0,
                                        title: item.Data.EventTitle,
                                        eventTypeId: item.Data.EventTypeId,
                                        programTypeId: item.Data.ProgramTypeId,
                                        ageGroupId: item.Data.AgeLevelId,
                                        programTemplateId: item.Data.PBTemplateId,
                                        programTypeCode: item.Data.ProgramTypeCode,
                                    });
                            }
                        },
                        editEvent: function (evt, dataItem) {
                            var uid = $(evt.target).closest('.k-task').attr("data-uid");
                            var event = $scope.scheduler.occurrenceByUid(uid);
                            var totalDays = 0;
                            var oneDay = 24 * 60 * 60 * 1000;
                            var sDate = 0;
                            var eDate = 0;
                            if (event !== undefined) {
                                sDate = event.start.getDate();//getDateOnyFromDateTime(event.start);
                                eDate = event.end.getDate();
                            }
                            totalDays = eDate - sDate + 1;//= Math.round(Math.abs((eDate - sDate) / (oneDay)) + 2);
                            if (count < totalDays) {
                                count = count + 1
                                return
                            }
                            else {
                                count = 1;
                                editEventDetails = {};
                                if (dataItem.head || dataItem.middle || dataItem.tail) {
                                    if (editEventUID !== uid) {
                                        editEventUID = uid;
                                        openEventEditDialog = true;
                                    }
                                    else {
                                        openEventEditDialog = false;
                                    }
                                }
                                var openEditDialog = ((dataItem.format === '{0:t}-{1:t}' && dataItem.middle === undefined) || openEventEditDialog);
                                if (!openEditDialog) {
                                    evt.preventDefault();
                                    return;
                                }
                                //event.startDate = moment(event.start).format('MM/DD/YYYY h:mm a');
                                //event.endDate = moment(event.end).format('MM/DD/YYYY h:mm a');
                                //dataItem.startDate = moment(event.start).format('MM/DD/YYYY h:mm a');
                                //dataItem.endDate = moment(event.end).format('MM/DD/YYYY h:mm a');
                                $scope.scheduler.editEvent(event);
                            }
                        },
                        edit: function (e) {

                            updateWholeSeriesIndividual = false;

                            //if (e.event.programTemplateId == "") {
                            //    e.event.programTemplateId = $scope.testId.toString();
                            //    $scope.apply();
                            //}

                            if (e.event.recurrenceId != 0) {
                                $scope.isCurrentOccurrence = true;
                            }
                            else {
                                $scope.isCurrentOccurrence = false;
                            }
                            if (editEventBySearchEventTitle) {
                                e.event.recurrenceRule = recurrenceRuleAdd;
                                recurrenceRuleAdd = null;
                            }
                            if (e.event.recurrenceRule == "" || e.event.recurrenceRule == null) {
                                $scope.showHideInvidualEventCheckBox = false;
                            }
                            isCopyEventClick = false;

                            $scope._eventDetail = {};

                            if (e.event.eventMetaId || e.event.recurrenceId) {

                                // prevent edit slider in ipad when readonly case
                                if (!e.event.allowAddEdit) {
                                    e.preventDefault();
                                }

                                //mobilSchedulerWindowOpen(e.event.allowAddEdit);
                                //slider hack    $('#TestSchedularSlider').filter(':hidden')
                                //if (!$scope.isTabNMob && e.event.AllowAddEdit) {
                                //    setTimeout(function () {
                                //        if (global.openedSliderQue.length == 0) {
                                //             $('#TestSchedularSliderBody').html('');
                                //            global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                                //        }
                                //        $('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#TestSchedularSliderBody');
                                //        $('.k-overlay + .k-widget.k-window').detach();
                                //        $('.k-overlay').detach();
                                //    }, 1000);
                                //}

                                var detailParams = {
                                    EventMetaId: (e.event.recurrenceId !== 0 && e.event.eventMetaId === 0) ? e.event.recurrenceId : e.event.eventMetaId,
                                    OwnerOrganizationId: _orgId,
                                    UserTimezone: global.userTimezoneOffset,
                                    OverrideByEventTimeZone: true,
                                    UserId: (_isParent) ? _selectedChildUserId : 0
                                };

                                API.getWithParams('/Scheduler/GetEventDetailById', detailParams, { ShowLoader: true }).then(function (data) {
                                    $scope._isEventImgaeRemove = false;
                                    $scope.attendeesIdList = [];
                                    angular.copy(data.Invitees, $scope.invitessListPush);
                                    //$scope.invitessListPush = data.Invitees;
                                    $scope.orginalInviteesNameList = data.Invitees;
                                    //$scope.orginalInviteesNameList = [];
                                    //if (data.Attendees && data.Attendees.length > 0) {
                                    //    angular.copy(data.Attendees, $scope.attendeesIdList);
                                    //}
                                    if (data.Invitees) {
                                        for (var i = 0; i < data.Invitees.length; i++) {
                                            $scope.attendeesIdList.push(data.Invitees[i].ID);
                                        }
                                    }
                                    data.AddNewInviteesInAllIndividualEvents = false;
                                    //discount section
                                    $scope._discountListPush = [];
                                    $scope.orginalDiscountList = [];
                                    var tempObjDiscount = null;
                                    //event image
                                    $scope.eventImage = "";
                                    data.EventImage = data.EventImage ? data.EventImage : "";
                                    $scope.eventImage = data.EventImage;
                                    $scope.croppedEventImg = { EventImg: '' };
                                    $scope.selectedEventImg = '';
                                    // event doc
                                    $scope.evtDocUpload = [];
                                    $scope.evtDocFiles = [];
                                    $scope.evtDocRemove = false;
                                    data.EventDocument = data.EventDocument ? data.EventDocument : "";

                                    /*Individual group events*/
                                    $scope._selectedGroupEvents = [];
                                    $scope.groupEventFee = 0.00;

                                    angular.forEach(data.DiscountList, function (v, k) {
                                        tempObjDiscount = {
                                            DiscountId: v.DiscountId,
                                            DiscountName: v.DiscountName,
                                            CouponCode: v.CouponCode,
                                            index: v.DiscountId
                                        };
                                        $scope._discountListPush.push(tempObjDiscount);
                                        $scope.orginalDiscountList.push(tempObjDiscount);
                                    });

                                    //data.TeamRosterStatus = e.event.teamRosterStatus;
                                    //Reservation
                                    $(".my-rev-chk").prop("checked", false);

                                    $timeout(function () {
                                        if (data.LocationId) {
                                            var location = global.getMatchedPropertyByProperty($scope._eventLocationLookup, "LocationId", data.LocationId, null);
                                            if (location && location.HasStation) {
                                                $scope.isReservationEnabled = true;
                                            }
                                            if (data.ReservationId > 0) {
                                                $scope._selectedReservation = {
                                                    ReservationId: data.ReservationId,
                                                    Title: data.ReservationTitle,
                                                    StationId: data.StationId,
                                                    StationName: data.StationName
                                                }
                                                $scope.isReservationEnabled = true;
                                            }
                                            else {
                                                $scope._selectedReservation = null;
                                            }
                                        }
                                        else {
                                            data.LocationId = "";
                                        }
                                    }, 999);

                                    editEventDetails = data;

                                    //shared event detail service
                                    sharedEventDataService.resetData();
                                    sharedEventDataService.setData(data);

                                    $scope.showHideProgramType = false;
                                    //$scope.isEventServiceOrProductType = false;
                                    $scope.tournamentFlag = false;
                                    $scope.hitterHandicapFlag = false;

                                    $scope.selectedSeasionId = 0;

                                    $scope.ChangedTeamId = editEventDetails.SeasonTeamId;

                                    if (data.ProgramTypeCode === 'TRYOUT') {
                                        $scope.isTryoutEvent = true;
                                        $scope.isTryoutFlag = true;
                                    }
                                    else {
                                        $scope.isTryoutEvent = false;
                                        $scope.isTryoutFlag = false;
                                    }
                                    $scope.programTemplateName = '';
                                    var AgeGroupName = '';
                                    if (data.AgeGroupName != null && data.ProgramTemplateName !== null) {
                                        AgeGroupName = "(" + data.AgeGroupName + ")";
                                    }
                                    if (data.ProgramTemplateName !== null) {
                                        $scope.programTemplateName = data.ProgramTemplateName + AgeGroupName;
                                        $scope.programTemplateId = data.ProgramTemplateId;
                                    }
                                    if (data.RecurrenceRule != null && data.RecurrenceRule != "" && e.event.allowAddEdit) {
                                        var createIndividualElement = $("#createIndividualEvent").data("kendoMobileSwitch");
                                        if (createIndividualElement) {
                                            createIndividualElement.check(false);
                                            createIndividualElement.trigger('change');
                                        }
                                        $scope.showHideInvidualEventCheckBox = true;
                                    }

                                    if (data.ImportanceLevel) {
                                        $scope.importanceLevelVal = data.ImportanceLevel;
                                        if (data.ImportanceLevel == "H") {
                                            $('#highImpportance').prop("checked", true);
                                        }
                                        else {
                                            $('#lowImpportance').prop("checked", true);
                                        }
                                        scheduler.getAddImportanceClass(data.ImportanceLevel);
                                    }
                                    $('.k-window-title').text(data.EventTitle);

                                    if (data.MaxMemberAllowed > 0) {
                                        $scope.availableSeats = parseInt(data.MaxMemberAllowed) - data.SignupCount;
                                    }
                                    if ($scope.availableSeats <= 0) {
                                        $scope.availableSeats = 0;
                                    }
                                    if (data.EventTypeId != null && $scope.eventTypeDataSource1) {
                                        var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", data.EventTypeId, "LookUpName");
                                        if (lookUpName == "program") {
                                            $scope.showHideProgramType = true;
                                            $scope.tournamentFlag = true;
                                        }
                                        else if (lookUpName == "tournament") {
                                            $scope.tournamentFlag = true;
                                        }

                                        if (lookUpName === "services" || lookUpName === "products") {
                                            $scope.isEventServiceOrProductType = true;
                                            $scope.PublicEventModel.IsPublicEvent = true;
                                        }
                                        else {
                                            $scope.isEventServiceOrProductType = false;
                                            $scope.PublicEventModel.IsPublicEvent = false;
                                        }
                                    }
                                    else if (data.EventTypeId != null && !$scope.eventTypeDataSource1) {
                                        $timeout(function () {
                                            var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", data.EventTypeId, "LookUpName");
                                            if (lookUpName == "program") {
                                                $scope.showHideProgramType = true;
                                                $scope.tournamentFlag = true;
                                            }
                                            else if (lookUpName == "tournament") {
                                                $scope.tournamentFlag = true;
                                            }

                                            if (lookUpName === "services" || lookUpName === "products") {
                                                $scope.isEventServiceOrProductType = true;
                                                $scope.PublicEventModel.IsPublicEvent = true;
                                            }
                                            else {
                                                $scope.isEventServiceOrProductType = false;
                                                $scope.PublicEventModel.IsPublicEvent = false;
                                            }
                                        }, 1000);
                                    }
                                    if (filterByCondition.moduleName == 'TryOut') {
                                        $scope.showHideProgramType = true;
                                    }
                                    recurrenceExceptionLength = (editEventDetails.RecurrenceException !== undefined && editEventDetails.RecurrenceException !== null) ? editEventDetails.RecurrenceException.length : 0;
                                    if (data.RecurrenceRule != null && data.RecurrenceRule != "") {
                                        $scope.signupTextValue = "SIGN UP FOR ALL SERIES";
                                        $scope.signUpBtnText = "FOR ALL SERIES";
                                    }
                                    else {
                                        $scope.signupTextValue = "SIGN UP";
                                        $scope.signUpBtnText = "";
                                    }
                                    //if admin & invited, show sign up button
                                    try {
                                        var selfCoachId = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'CoachId');
                                        selfCoachId = selfCoachId + ":Coach";

                                        //if (data.Attendees && data.Attendees.indexOf(selfCoachId) > -1) {
                                        if (global.getMatchedCountByProperty(data.Invitees, "ID", selfCoachId) > 0) {
                                            $scope.showBtnSignUpForAdmin = true;
                                        }
                                        else {
                                            $scope.showBtnSignUpForAdmin = false;
                                        }
                                    } catch (e) {
                                        $scope.showBtnSignUpForAdmin = false;
                                    }
                                    if (!!e.event.allowAddEdit && data.IsPrivate == true && _orgId && _orgId != '0') {
                                        isPrivateFunction();
                                    }

                                    $scope.evtModel.CheckAttendance = editEventDetails.CheckAttendance;
                                    $scope.PublicEventModel.IsPublicEvent = editEventDetails.IsPublicEvent;

                                    mapEventDetail(editEventDetails, e.event); //fromObj, toObj (assign into  e.event for binding.)

                                    // quick fix for issue - kendoUI dropdown model change on initial load
                                    setTimeout(function () {
                                        try {
                                            e.event.eventTimezone = editEventDetails.EventTimeZone;
                                            e.event.eventCoaches = editEventDetails.EventCoaches;
                                            e.event.surveyId = editEventDetails.SurveyId;
                                            e.event.locationId = editEventDetails.LocationId;
                                        } catch (e) { }
                                    }, 500);

                                    // $scope._eventStartDatePlayer is used for readonly view only, don't use for edit view
                                    //if (data.RecurrenceRule) {
                                    //    $scope._eventStartDatePlayer = moment(e.event.start).format("YYYY-MM-DDTHH:mm:ss.SSSS") + "Z"; //e.event.start => gives UTC date
                                    //    $scope._eventEndDatePlayer = moment(e.event.end).format("YYYY-MM-DDTHH:mm:ss.SSSS") + "Z"; // e.event.end;
                                    //}
                                    //else {
                                    //    $scope._eventStartDatePlayer = data.StartDateWithTimeZone;
                                    //    $scope._eventEndDatePlayer = data.EndDateWithTimeZone;
                                    //}
                                    $scope._eventStartDatePlayer = data.StartDateWithTimeZone;
                                    $scope._eventEndDatePlayer = data.EndDateWithTimeZone;
                                    $scope.PaymentStatusCheck = false;

                                    $scope.tempSurveyId = editEventDetails.SurveyId;
                                    if (!e.event.allowAddEdit) {
                                        $scope.sTime = moment(e.event.start).format('h:mm A');
                                        $scope.eTime = moment(e.event.end).format('h:mm A');
                                        data.StartDate = e.event.start;
                                        data.EndDate = e.event.end;
                                    }
                                    $scope._signUpRequired.EventMetaId = data.EventMetaId;
                                    $scope._eventDetail = data;

                                    $scope._eventDetail.AvailableSeats = parseInt(data.MaxMemberAllowed) - parseInt(data.SignupCount);
                                    try {
                                        if ($scope._eventDetail.TournamentUrl.indexOf("http") < 0) {
                                            $scope._eventDetail.TournamentUrl = "http://" + $scope._eventDetail.TournamentUrl;
                                        }
                                    } catch (ex) { console.log(ex); }
                                    $scope._eventDetail.EventDate = '';
                                    var sDate = moment($scope._eventDetail.StartDate.toString()).format('MM/DD/YYYY');
                                    var eDate = moment($scope._eventDetail.EndDate.toString()).format('MM/DD/YYYY');

                                    if (sDate == eDate) {
                                        $scope._eventDetail.EventDate = $scope._eventDetail.StartDate;
                                    } else {
                                        $scope._eventDetail.EventDate = '';
                                    }

                                    if (data.CanExecute === true) {
                                        $scope.isProgramExecuteEnabled = true;
                                    }
                                    else {
                                        $scope.isProgramExecuteEnabled = false;
                                    }
                                    if (data.EventType === "HitterHandicap") {
                                        $scope.hitterHandicapFlag = true;
                                    }
                                    $scope.programStatus = data.ProgramStatus;
                                    cStartDate = moment.utc(data.StartDateWithTimeZone).format('MM/DD/YYYY h:mm A');
                                    cEndDate = moment.utc(data.EndDateWithTimeZone).format('MM/DD/YYYY h:mm A');
                                    cLocation = data.LocationId;
                                    if (data.LocationId) {
                                        cLocation = data.LocationId;
                                    } else {
                                        cLocation = '';
                                    }

                                    cProgramTemplateId = data.ProgramTemplateId;
                                    angular.copy(data.Invitees, oldInvitees);
                                    angular.copy(data.EmailInvitees, oldEmailInvitees);
                                    angular.copy(data.EventCoaches, oldCoachInvitees);


                                    //to handle cancel sign up to interest state
                                    if (data.AcceptType === "I") {
                                        tempAcceptType = data.AcceptType;
                                    }
                                    else {
                                        tempAcceptType = "";
                                    }

                                    if (data.FeeAmount > 0) {
                                        $scope._calculateFeeSummary(data.FeeAmount, data.CreditCardFeesByInvitee, data.TransactionFeesByInvitee);

                                        //transaction fee setting for player
                                        if (!_isCoach) {

                                            getPPNTransactionFeeSetting(data.OwnerOrganizationId);
                                            //    FeeAmount: data.FeeAmount,
                                            //    CreditCardFeesByInvitee: data.CreditCardFeesByInvitee,
                                            //    TransactionFeesByInvitee: data.TransactionFeesByInvitee
                                            //}, $scope);
                                        }
                                    }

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
                                        var selEvent = data.EventList[selectedEvtIdx];

                                        if (selectedEvtIdx > -1) {
                                            if (data.EventList[selectedEvtIdx].WillPayByCash !== 1) {
                                                if (selEvent.PaymentStatusLookupName !== 'refunded' && selEvent.PaymentStatusLookupName !== 'partiallyrefunded') {
                                                    data.EventList[selectedEvtIdx].IsGrpEvtSelected = true;
                                                    $("#grp-event-" + data.EventMetaId).prop("checked", true);

                                                } else {
                                                    data.EventList[selectedEvtIdx].IsGrpEvtSelected = false;
                                                    $("#grp-event-" + data.EventMetaId).prop("checked", false);

                                                }
                                                //data.EventList[selectedEvtIdx].IsGrpEvtSelected = true;
                                                $timeout(function () {
                                                    // $("#grp-event-" + data.EventMetaId).prop("checked", true);
                                                    $scope.onGroupEventSelect(data.EventList[selectedEvtIdx]);
                                                }, 1000);
                                            }
                                        }
                                    }

                                    $scope.addNewEvent = false;
                                    // handle edit/read view according to permission
                                    if (e.event.allowAddEdit) {

                                        //mobilSchedulerWindowOpen(e.event.allowAddEdit);

                                        if (e.event.allowAddEdit && e.event.isSeriesIndividual) {
                                            seriesIndividualDialogService.showDialog('Edit Individual Series', 'Do you want to edit only this event occurrence or the whole series?')
                                                .then(function (res) {
                                                    // whole
                                                    updateWholeSeriesIndividual = true;
                                                    e.event.addNewInviteesInAllIndividualEvents = true;
                                                    e.event.singleFeeForGroupEvent = $scope._eventDetail.SingleFeeForGroupEvent;
                                                    e.event.isCopyEvent = true;
                                                    $scope.currentOccCaseIndividualSwitch = false;
                                                    mobilSchedulerWindowOpen(e.event.allowAddEdit);
                                                }, function () {
                                                    //individual
                                                    e.event.isCopyEvent = false;
                                                    updateWholeSeriesIndividual = false;
                                                    e.event.singleFeeForGroupEvent = $scope._eventDetail.SingleFeeForGroupEvent;
                                                    $scope.currentOccCaseIndividualSwitch = true;
                                                    mobilSchedulerWindowOpen(e.event.allowAddEdit);
                                                });
                                        } else {
                                            mobilSchedulerWindowOpen(e.event.allowAddEdit);
                                        }

                                    }
                                    else {
                                        $(".k-overlay").remove();
                                        $scope.checkSignupDueDateExpired = false;
                                        //$scope.availableSeats = 0;
                                        if ($scope._eventDetail.EventAcceptedFlag !== true) {
                                            $scope._eventDetail.EventAcceptedFlag = false;
                                        }
                                        e.preventDefault();
                                        $scope.currentDate = moment(new Date()).format('MM/DD/YYYY h:mm a');

                                        if (_isCoach) {
                                            //$("#radOnlyEvent").modal('show');
                                            $timeout(function () {
                                                global.slideModalShow('#coachReadOnlyTemplateSlider', '.page-header', 'M');
                                            }, 500);
                                            $scope._eventDetail.Description = global.convertTextLinkToHtmlLinks($scope._eventDetail.Description);
                                            $timeout(function () {
                                                $(".description-wrapper pre").html("");
                                                $(".description-wrapper pre").html($scope._eventDetail.Description);
                                            }, 300);

                                        } else {
                                            $timeout(function () {
                                                global.slideModalShow('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
                                            }, 1000);
                                            $scope._eventDetail.Description = global.convertTextLinkToHtmlLinks($scope._eventDetail.Description);
                                            $timeout(function () {
                                                $(".description-wrapper pre").html("");
                                                $(".description-wrapper pre").html($scope._eventDetail.Description);
                                            }, 300);
                                        }

                                    }
                                }, function (res) {
                                    // Do not show edit/read slider when API error occurs
                                    $('.k-overlay + .k-widget.k-window').detach();
                                    $(".k-overlay").remove();
                                    $('.k-widget .k-window').remove();
                                    e.preventDefault();
                                });
                            }

                            e.event.dirty = true;
                            setTimeout(function () {
                                editEventUID = '';
                            }, 1000);
                            if (e.event.eventMetaId === 0) {
                                return;
                            }
                            else {
                                e.event.dirty = true;
                            }
                        },
                        save: function (e) {
                            try {
                                /* this does not always work so there is a flag 'showAddEventButton' to handle case when 'e or e.event = undefined'  */
                                if (e === undefined) {
                                    e = {};
                                }
                                if (e.event === undefined) {
                                    e.event = {};
                                }
                            } catch (err) {
                                console.log(err);
                            }
                            e.event.ageGroupId = $scope.AgeGroupId;
                            e.event.IsDragged = false;
                            if ($scope.importanceLevelVal) {
                                e.event.importanceLevel = $scope.importanceLevelVal;
                            }
                            else { e.event.importanceLevel = ''; }
                            if (!e.event.allowAddEdit == true && !e.event.eventMetaId == 0) {
                                alert('You do not have permission to reschedule the Event...');
                                e.preventDefault();
                            }
                            if (!e.event.isSignUpRequired) {
                                e.event.waitingListAllowed = false;
                            }
                            ///checkDestroyCondition = true;
                            if (e.event.allowAddEdit == true && e.event.endDate == undefined && e.event.startDate == undefined) {
                                e.event.startDate = moment(e.event.start).format('MM/DD/YYYY h:mm A');
                                e.event.endDate = moment(e.event.end).format('MM/DD/YYYY h:mm A');
                                //e.event.signUpDueDate = null;// moment(e.event.end).format('MM/DD/YYYY h:mm A');
                                e.event.IsDragged = true;
                            }
                            return e;
                        },
                        cancel: function (e) {
                            if (filterByCondition.moduleName == "ProgramBuilder") {
                                $('.km-pane-wrapper').attr('style', 'display: none !important');
                            }
                            cProgramTemplateId = 0;
                            isCopyEventClick = false;
                            mobileShcedulerWindowClose();
                            checButtonClick = true;
                        },
                        remove: function (e) {
                            DeleteRecurrenceEvent = 1;
                            if (e.event.recurrenceException != "") {
                                hasRecurrenceException = true;
                            }
                            deleteID = e.event.eventMetaId;
                            if (!e.event.allowAddEdit == true) {
                                unSubscribeFlage = true;
                            }
                            checkDestroyCondition = true;
                            //   e.preventDefault();
                        },
                        resizeEnd: function (e) {
                        },
                        moveStart: function (e) {
                        },
                        moveEnd: function (e) {
                            e.event.IsDragged = true;
                            e.event.eventTimezone = global.userTimezoneOffset;
                            if (!e.event.allowAddEdit == true) {
                                alert('You do not have permission to reschedule the Event...');
                                e.preventDefault();
                            }
                            return e;
                        },
                        currentTimeMarker: false,
                        resources: [
                            {
                                field: "coachId",
                                title: "Coach",
                                name: "Coaches",
                                dataSource: {
                                    transport: {
                                        read: function (e) {
                                            var filteredCoachReseource = [];
                                            if ($scope.coachResource && $scope.coachResource.length) {
                                                if ($scope._filterParamObj.CoachIds && $scope._filterParamObj.CoachIds.length) {
                                                    for (var i = 0; i < $scope._filterParamObj.CoachIds.length; i++) {
                                                        filteredCoachReseource.push(global.getMatchedPropertyByProperty($scope.coachResource, 'CoachId', $scope._filterParamObj.CoachIds[i]));
                                                    }
                                                }
                                                //else {
                                                //var selfCoach = global.getMatchedPropertyByProperty($scope.coachResource, 'CoachId', localStorageService.getMyCoachId());
                                                //if (selfCoach) {
                                                //$scope._filterParamObj.CoachIds = [];
                                                //$scope._filterParamObj.CoachIds.push(selfCoach.CoachId);
                                                //filteredCoachReseource.push(selfCoach);
                                                //}
                                                //}
                                            }
                                            e.success(filteredCoachReseource || []);
                                        }
                                    }
                                },
                                dataValueField: "CoachId",
                                dataTextField: "CoachName"
                            }
                        ],
                        dataBound: function (e) {
                            var scheduler = e.sender;



                            $(".k-event").each(function () {
                                var uid = $(this).data("uid");

                                if (uid) {
                                    var event = scheduler.occurrenceByUid(uid);
                                    if (event && !event.recurrenceRule && !event.recurrenceId) {

                                        $(this).find(".k-event-delete").click(function (clc) {
                                            dialogService.showDialog('Delete Event Confirmation', 'Do you want to delete this event "' + event.title + '" ?', event.isSeriesIndividual)
                                                .then(function (res) {
                                                    isOpenDeleteConfirmDialog = true;
                                                    if (res === true) {
                                                        deleteAllIndividualEvents = true;
                                                    }
                                                    else {
                                                        deleteAllIndividualEvents = false;
                                                    }

                                                    scheduler.removeEvent(uid);
                                                }, function () {
                                                    //cancel
                                                    deleteAllIndividualEvents = false;
                                                });
                                            clc.preventDefault();
                                            clc.stopPropagation();
                                        });

                                    }
                                }
                            });

                            $("#scheduler .k-view-coach").click(function (e) {
                                if (!$scope._filterParamObj.CoachIds || !$scope._filterParamObj.CoachIds.length) {
                                    var selfCoach = global.getMatchedPropertyByProperty($scope.coachResource, 'CoachId', localStorageService.getMyCoachId());
                                    if (selfCoach) {
                                        $scope._filterParamObj.CoachIds = [];
                                        $scope._filterParamObj.CoachIds.push(selfCoach.CoachId);
                                        $scope.scheduler.resources[0].dataSource.read()
                                    }
                                }
                                setTimeout(function () {
                                    $('.k-slot-cell, .k-today, .k-today.k-nonwork-hour').css({ 'width': '243px' });
                                    var requireCalenderWidth = $('#scheduler > div.k-floatwrap.k-header.k-scheduler-toolbar').width() - $('#scheduler > table > tbody > tr:nth-child(1) > td:nth-child(1) > div > table').width();
                                    $('#scheduler > table > tbody > tr:nth-child(2) > td:nth-child(2) > div').width(requireCalenderWidth);
                                    $('#scheduler > table > tbody > tr:nth-child(1) > td:nth-child(2) > div > div').width(requireCalenderWidth - 17);

                                }, 1000);



                            });

                            //Hide date row in coach view
                            $('table.k-scheduler-coachview tr:first .k-scheduler-table').eq(1).find('tr').eq(1).hide();
                            $('table.k-scheduler-coachview tr:first .k-scheduler-table').eq(0).find('tr').eq(1).hide();
                        }
                    }
                    return schedulerOptions;
                },
                checkJoinWithNewOrgSignupAndResetRole: function (ownerOrganizationId) {
                    var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                    var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', ownerOrganizationId, null);
                    if (!org) {
                        var orgId = _orgId;
                        var orgData = null;
                        API.get('/organization/GetCurrentUserRoles').then(function (d) {
                            if (d.Data && d.Data['ROLELIST']) {
                                localStorage['_Roles'] = JSON.stringify(d.Data);
                            }
                            var rolelist = d.Data['ROLELIST'];
                            if (rolelist.length > 0) {
                                if (orgId && orgId !== '0') {
                                    orgData = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', orgId, null);
                                }
                            }
                            if (orgData !== null) {
                                $.get(baseURL + '/User/SetOrgRole/' + orgData['RoleName']).success(function (res) {
                                    localStorage['_OrgId'] = orgData['OrganizationId'];
                                    localStorage['_GoverningOrg'] = orgData['GoverningOrganization'];
                                    localStorage['_OrgTimezone'] = orgData['TimeZone'];
                                    localStorage['_OrgSeasonId'] = orgData['OrgSeasons'].length > 0 ? orgData['OrgSeasons'][0].SeasonId : 0;
                                    localStorage['_OrgSportsId'] = orgData['SportsId'];
                                    localStorage['_OrgSportsName'] = orgData['SportsLookupName'];
                                    localStorage['_OrgLogo'] = orgData['OrganiztionLogo'] || "";
                                    localStorage['_OrgTypeLookupName'] = orgData['OrgTypeLookupName'];
                                    localStorage['_IsParentOrg'] = orgData['IsParentOrg'];
                                    $timeout(function () {
                                        location.reload();
                                    }, 1000);
                                });
                            }
                        });
                    }
                },
                refreshEventDetail: function (eventMetaId, $scope, callback) {

                    function convertTextLinkToHtmlLinks(text) {
                        var exp = /(\b(https?|ftp|file):\/\/[-A-Z0-9+&@#\/%?=~_|!:,.;]*[-A-Z0-9+&@#\/%=~_|])/ig;
                        if (!text)
                            text = "";
                        var text1 = text.replace(exp, "<a href='$1' target='_blank'>$1</a>");
                        var exp2 = /(^|[^\/])(www\.[\S]+(\b|$))/gim;
                        return text1.replace(exp2, '$1<a target="_blank" href="http://$2">$2</a>');
                    };
                    if (eventMetaId) {

                        var detailParams = {
                            EventMetaId: eventMetaId,
                            OwnerOrganizationId: _orgId,
                            UserTimezone: global.userTimezoneOffset,
                            OverrideByEventTimeZone: true,
                            UserId: (_isParent) ? _selectedChildUserId : 0
                        };

                        API.getWithParams('/Scheduler/GetEventDetailById', detailParams, { ShowLoader: true }).then(function (data) {

                            if (data) {
                                $scope._eventDetail = {};

                                $("#select-all-grp-events").prop("checked", false);
                                $scope.isGrpEvtAllSelected = false;

                                $scope.attendeesIdList = [];
                                angular.copy(data.Invitees, $scope.invitessListPush);
                                $scope.orginalInviteesNameList = data.Invitees;
                                if (data.Invitees) {
                                    for (var i = 0; i < data.Invitees.length; i++) {
                                        $scope.attendeesIdList.push(data.Invitees[i].ID);
                                    }
                                }

                                data.AddNewInviteesInAllIndividualEvents = false;

                                //discount section
                                $scope._discountListPush = [];
                                $scope.orginalDiscountList = [];
                                var tempObjDiscount = null;

                                //event image
                                $scope.eventImage = "";
                                data.EventImage = data.EventImage ? data.EventImage : "";
                                $scope.eventImage = data.EventImage;
                                $scope.croppedEventImg = { EventImg: '' };
                                $scope.selectedEventImg = '';

                                // event doc
                                $scope.evtDocUpload = [];
                                $scope.evtDocFiles = [];
                                $scope.evtDocRemove = false;
                                data.EventDocument = data.EventDocument ? data.EventDocument : "";

                                /*Individual group events*/
                                $scope._selectedGroupEvents = [];
                                $scope.groupEventFee = 0.00;

                                angular.forEach(data.DiscountList, function (v, k) {
                                    tempObjDiscount = {
                                        DiscountId: v.DiscountId,
                                        DiscountName: v.DiscountName,
                                        CouponCode: v.CouponCode,
                                        index: v.DiscountId
                                    };
                                    $scope._discountListPush.push(tempObjDiscount);
                                    $scope.orginalDiscountList.push(tempObjDiscount);
                                });

                                if (data.LocationId == null) {
                                    data.LocationId = "";
                                }

                                editEventDetails = data;
                                $scope.PaymentStatusCheck = false;

                                $scope.showHideProgramType = false;
                                $scope.tournamentFlag = false;
                                if (data.ProgramTypeCode === 'TRYOUT') {
                                    $scope.isTryoutEvent = true;
                                    $scope.isTryoutFlag = true;
                                }
                                else {
                                    $scope.isTryoutEvent = false;
                                    $scope.isTryoutFlag = false;
                                }
                                $scope.programTemplateName = '';
                                var AgeGroupName = '';
                                if (data.AgeGroupName && data.ProgramTemplateName) {
                                    AgeGroupName = "(" + data.AgeGroupName + ")";
                                }
                                if (data.ProgramTemplateName) {
                                    $scope.programTemplateName = data.ProgramTemplateName + AgeGroupName;
                                    $scope.programTemplateId = data.ProgramTemplateId;
                                }

                                if (data.ImportanceLevel) {
                                    $scope.importanceLevelVal = data.ImportanceLevel;
                                    if (data.ImportanceLevel === "H") {
                                        $('#highImpportance').prop("checked", true);
                                    }
                                    else {
                                        $('#lowImpportance').prop("checked", true);
                                    }
                                    scheduler.getAddImportanceClass(data.ImportanceLevel);
                                }
                                $('.k-window-title').text(data.EventTitle);

                                if (data.MaxMemberAllowed > 0) {
                                    $scope.availableSeats = parseInt(data.MaxMemberAllowed) - data.SignupCount;
                                }
                                if ($scope.availableSeats <= 0) {
                                    $scope.availableSeats = 0;
                                }
                                if (data.EventTypeId != null && $scope.eventTypeDataSource1) {
                                    var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", data.EventTypeId, "LookUpName");
                                    if (lookUpName == "program") {
                                        $scope.showHideProgramType = true;
                                        $scope.tournamentFlag = true;
                                    }
                                    else if (lookUpName == "tournament") {
                                        $scope.tournamentFlag = true;
                                    }

                                    if (lookUpName == "services" || lookUpName == "products") {
                                        $scope.isEventServiceOrProductType = true;
                                        $scope.PublicEventModel.IsPublicEvent = true;
                                    }
                                    else {
                                        $scope.isEventServiceOrProductType = false;
                                        $scope.PublicEventModel.IsPublicEvent = false;
                                    }
                                }
                                else if (data.EventTypeId && !$scope.eventTypeDataSource1) {
                                    $timeout(function () {
                                        var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", data.EventTypeId, "LookUpName");
                                        if (lookUpName == "program") {
                                            $scope.showHideProgramType = true;
                                            $scope.tournamentFlag = true;
                                        }
                                        else if (lookUpName == "tournament") {
                                            $scope.tournamentFlag = true;
                                        }

                                        if (lookUpName === "services" || lookUpName === "products") {
                                            $scope.isEventServiceOrProductType = true;
                                            $scope.PublicEventModel.IsPublicEvent = true;
                                        }
                                        else {
                                            $scope.isEventServiceOrProductType = false;
                                            $scope.PublicEventModel.IsPublicEvent = false;
                                        }
                                    }, 1000);
                                }

                                recurrenceExceptionLength = editEventDetails.RecurrenceException ? editEventDetails.RecurrenceException.length : 0;
                                if (data.RecurrenceRule != null && data.RecurrenceRule != "") {
                                    $scope.signupTextValue = "SIGN UP FOR ALL SERIES";
                                    $scope.signUpBtnText = "FOR ALL SERIES";
                                }
                                else {
                                    $scope.signupTextValue = "SIGN UP";
                                    $scope.signUpBtnText = "";
                                }

                                if (data.IsPrivate == true && _orgId && _orgId != '0') {
                                    isPrivateFunction();
                                }

                                $scope._eventStartDatePlayer = data.StartDateWithTimeZone;
                                $scope._eventEndDatePlayer = data.EndDateWithTimeZone;

                                $scope.tempSurveyId = editEventDetails.SurveyId;
                                if (!data.AllowAddEdit) {
                                    $scope.sTime = moment(data.StartDate).format('h:mm A');
                                    $scope.eTime = moment(data.EndDate).format('h:mm A');
                                }
                                if ($scope._signUpRequired) {
                                    $scope._signUpRequired.EventMetaId = data.EventMetaId;
                                }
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
                                    var selEvent = data.EventList[selectedEvtIdx];
                                    if (selectedEvtIdx > -1) {
                                        if (data.EventList[selectedEvtIdx].WillPayByCash !== 1) {
                                            if (selEvent.PaymentStatusLookupName !== 'refunded' && selEvent.PaymentStatusLookupName !== 'partiallyrefunded') {
                                                data.EventList[selectedEvtIdx].IsGrpEvtSelected = true;
                                                $("#grp-event-" + data.EventMetaId).prop("checked", true);

                                            } else {
                                                data.EventList[selectedEvtIdx].IsGrpEvtSelected = false;
                                                $("#grp-event-" + data.EventMetaId).prop("checked", false);

                                            }
                                            // data.EventList[selectedEvtIdx].IsGrpEvtSelected = true;
                                            $timeout(function () {
                                                //  $("#grp-event-" + data.EventMetaId).prop("checked", true);
                                                $scope.onGroupEventSelect(data.EventList[selectedEvtIdx]);
                                            }, 999);
                                        }
                                    }
                                }

                                $scope._eventDetail = data;

                                try {
                                    if ($scope._eventDetail.TournamentUrl.indexOf("http") < 0) {
                                        $scope._eventDetail.TournamentUrl = "http://" + $scope._eventDetail.TournamentUrl;
                                    }
                                } catch (ex) { console.log(ex); }


                                $scope._eventDetail.AvailableSeats = parseInt(data.MaxMemberAllowed) - parseInt(data.SignupCount);

                                $scope._eventDetail.EventDate = '';
                                var sDate = moment($scope._eventDetail.StartDate.toString()).format('MM/DD/YYYY');
                                var eDate = moment($scope._eventDetail.EndDate.toString()).format('MM/DD/YYYY');

                                if (sDate == eDate) {
                                    $scope._eventDetail.EventDate = $scope._eventDetail.StartDate;
                                } else {
                                    $scope._eventDetail.EventDate = '';
                                }

                                if (data.CanExecute === true) {
                                    $scope.isProgramExecuteEnabled = true;
                                }
                                else {
                                    $scope.isProgramExecuteEnabled = false;
                                }

                                if ($scope._eventDetail.Description) {
                                    $scope._eventDetail.Description = convertTextLinkToHtmlLinks($scope._eventDetail.Description);
                                    $timeout(function () {
                                        $(".description-wrapper pre").html($scope._eventDetail.Description);
                                    }, 300);
                                }


                                $scope.programStatus = data.ProgramStatus;
                                cStartDate = moment.utc(data.StartDateWithTimeZone).format('MM/DD/YYYY h:mm A');
                                cEndDate = moment.utc(data.EndDateWithTimeZone).format('MM/DD/YYYY h:mm A');
                                cLocation = data.LocationId;
                                if (data.LocationId) {
                                    cLocation = data.LocationId;
                                } else {
                                    cLocation = '';
                                }

                                cProgramTemplateId = data.ProgramTemplateId;
                                angular.copy(data.Invitees, oldInvitees);
                                angular.copy(data.EmailInvitees, oldEmailInvitees);
                                angular.copy(data.EventCoaches, oldCoachInvitees);

                                //to handle cancel sign up to interest state
                                if (data.AcceptType === "I") {
                                    tempAcceptType = data.AcceptType;
                                }
                                else {
                                    tempAcceptType = "";
                                }

                                if (data.FeeAmount > 0) {
                                    $scope._calculateFeeSummary(data.FeeAmount, data.CreditCardFeesByInvitee, data.TransactionFeesByInvitee);
                                }

                                //transaction fee setting for player
                                if (!_isCoach) {
                                    getPPNTransactionFeeSetting(data.OwnerOrganizationId);
                                }

                                if (data.IsSeriesIndividual === true) {
                                    $("#select-all-grp-events").prop("checked", false);
                                    $scope.isGrpEvtAllSelected = false;
                                }

                                $scope.addNewEvent = false;
                                // handle edit/read view according to permission
                                if (!data.AllowAddEdit) {
                                    //$(".k-overlay").remove();
                                    $scope.checkSignupDueDateExpired = false;
                                    if ($scope._eventDetail.EventAcceptedFlag !== true) {
                                        $scope._eventDetail.EventAcceptedFlag = false;
                                    }
                                    $scope.currentDate = moment(new Date()).format('MM/DD/YYYY h:mm a');
                                }

                                sharedEventDataService.resetData();
                                sharedEventDataService.setData(data);

                                if (callback) {
                                    callback();
                                }

                            }
                            else {
                                $scope.isEventFound = false;
                            }

                        }, function (data) {
                            $scope.isEventFound = false;
                        });
                    }
                },
                getTimeZoneLookUpList: function () {
                    var timeZoneLookUpList = {
                        transport: {
                            read: function (e) {
                                API.get("/CommonLookup/GetGeneralLookupJSON/" + 'PPNTIMEZONE').then(function (data) {
                                    e.success(data.PPNTIMEZONE);
                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    }
                    return timeZoneLookUpList;
                },
                getEventTypeDateSource: function ($scope, defaultValue) {

                    $scope.eventType_kOptions = {
                        dataTextField: "EventTypeName",
                        dataValueField: "EventTypeId",
                        valuePrimitive: true,
                        dataSource: {
                            serverFiltering: false,
                            transport: {
                                read: function (e) {

                                    //if (localStorage._EventTypeList && localStorage._EventTypeList != null && localStorage._EventTypeList != 'null') {
                                    //    var data = [];
                                    //    var data = JSON.parse(localStorage._EventTypeList);
                                    //    if (defaultValue == "game") {
                                    //        var length = data.length;
                                    //        var objProType = '';
                                    //        for (var i = 0; i < length; i++) {
                                    //            if (data[i].LookUpName == "game") {
                                    //                objProType = data[i];
                                    //                data.splice(i, 1)
                                    //                data.unshift(objProType);
                                    //            }
                                    //        }
                                    //    }
                                    //    e.success(data);
                                    //} else {
                                    //    API.get("/EventType/GetEventTypes").then(function (result) {
                                    //        $scope.eventTypeDataSource1 = result['Data'];
                                    //        localStorage._EventTypeList = JSON.stringify(result['Data']);
                                    //        var data = result['Data'];
                                    //        if (defaultValue == "game") {
                                    //            var length = data.length;
                                    //            var objProType = '';
                                    //            for (var i = 0; i < length; i++) {
                                    //                if (data[i].LookUpName == "game") {
                                    //                    objProType = data[i];
                                    //                    data.splice(i, 1)
                                    //                    data.unshift(objProType);
                                    //                }
                                    //            }
                                    //        }
                                    //        e.success(data);
                                    //    });
                                    //}

                                    var model = {
                                        SportsId: _sportsID,
                                        OrganizationId: _orgId
                                    };


                                    API.getWithParams("/EventType/GetEventTypesV2", model).then(function (result) {
                                        $scope.eventTypeDataSource1 = result['Data'];
                                        $scope.isEventServiceOrProductType = false;
                                        //localStorage._EventTypeList = JSON.stringify(result['Data']);
                                        var data = result['Data'];
                                        if (defaultValue == "game") {
                                            var length = data.length;
                                            var objProType = '';
                                            for (var i = 0; i < length; i++) {
                                                if (data[i].LookUpName == "game") {
                                                    objProType = data[i];
                                                    data.splice(i, 1)
                                                    data.unshift(objProType);
                                                }
                                            }
                                        }
                                        e.success(data);
                                    });
                                }
                            }
                        },
                        headerTemplate: '<div class="dropdown-header"></div>',
                        valueTemplate: function (dataItem) {
                            if (!dataItem) {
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
                },
                getEventStatusDataSource: function ($scope) {
                    var eventStatusDataSource = {
                        transport: {
                            read: function (e) {
                                API.get("/Scheduler/GetEventStatus").then(function (data) {

                                    if (data && data["Data"]) {
                                        e.success(data["Data"]);
                                        $scope.eventStatusDataSource1 = data["Data"];
                                    } else {
                                        e.success([]);
                                    }

                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    };
                    return eventStatusDataSource;
                },
                getCoachDataSource: function ($scope) {
                    var coachDataSource = {
                        autoClose: false,
                        serverFiltering: false,
                        transport: {
                            read: function (e) {
                                API.get("/Scheduler/GetCoaches?orgId=" + _orgId + "&seasonId=" + _seasonId).then(function (data) {
                                    data = data.Data;
                                    if ($scope) {
                                        $scope.coachResource = [];
                                    }
                                    if (data) {
                                        if ($scope) {
                                            angular.copy(data, $scope.coachResource);
                                            //$scope.coachResource = data;
                                        }
                                        //var allCoach = {
                                        //    CoachId: "",
                                        //    CoachName: "All Coaches"
                                        //}
                                        //data.unshift(allCoach);

                                        e.success(data);
                                    } else {
                                        e.success([]);
                                    }

                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    };
                    return coachDataSource;
                },
                getAttendeesDataSource: function ($scope) {
                    var attendeesList = {
                        dataSource: {
                            schema: {
                                data: function (data) {
                                    var checkListCount = 0;
                                    var dataList = data["TeamAndPlayers"];
                                    angular.forEach($scope.invitessListPush, function (obj, key) {
                                        angular.forEach(dataList, function (dObj, key) {
                                            if (obj.ID === dObj.ID) {
                                                dObj.IsChecked = true;
                                                checkListCount = checkListCount + 1;
                                            }
                                        });
                                    });
                                    if (dataList.length === checkListCount) {
                                        $('#chk_pAll').prop('checked', true);
                                    }
                                    else {
                                        $('#chk_pAll').prop('checked', false);
                                    }
                                    $scope.inviteestPlayerList = dataList;
                                    return dataList;
                                },
                                total: function (data) {
                                    return data["Pagination"].TotalRecords;
                                }
                            },
                            transport: {
                                read: function (e) {
                                    var dir = "";
                                    var field = "";
                                    if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                        field = e.data.sort[0].field;
                                        dir = e.data.sort[0].dir;
                                    }
                                    var filterOptions = {};
                                    if ($scope.isDateOfBirth) {
                                        filterOptions = {
                                            OrganizationId: _orgId,
                                            Page: e.data.page,
                                            PageSize: e.data.pageSize,
                                            Dir: dir,
                                            Field: field,
                                            SeasonId: _seasonId,
                                            BirthDateFrom: $scope.inviteeFilter.DobStart ? $scope.inviteeFilter.DobStart : '',
                                            BirthDateTo: $scope.inviteeFilter.DobEnd ? $scope.inviteeFilter.DobEnd : '',
                                            FromCurrentSeasonOnly: $scope.inviteeFilter.CurrentSeasonOnly,
                                            TryoutNonMembers: $scope.inviteeFilter.TryoutNonMembers || false
                                        };
                                    }
                                    else {
                                        filterOptions = {
                                            OrganizationId: _orgId,
                                            Page: e.data.page,
                                            PageSize: e.data.pageSize,
                                            Dir: dir,
                                            Field: field,
                                            SeasonId: _seasonId,
                                            SearchText: $scope.inviteeFilter.Name ? $scope.inviteeFilter.Name : '',
                                            AgeGroupIdArray: $scope.inviteeFilter.AgeGroupIds ? $scope.inviteeFilter.AgeGroupIds.toString() : '',
                                            GraduationYearArray: $scope.inviteeFilter.GradYears ? $scope.inviteeFilter.GradYears.toString() : '',
                                            Type: $scope.inviteeFilter.Type ? $scope.inviteeFilter.Type : '',
                                            FromCurrentSeasonOnly: $scope.inviteeFilter.CurrentSeasonOnly,
                                            TryoutNonMembers: $scope.inviteeFilter.TryoutNonMembers || false,
                                            PositionArray: $scope.inviteeFilter.positionIds ? $scope.inviteeFilter.positionIds.toString() : ''
                                        };
                                    }
                                    API.getWithParams('/Scheduler/GetTeamsAndPlayersV2', filterOptions).then(function (data) {
                                        e.success(data["Data"]);
                                    });
                                }
                            },
                            pageSize: 20,
                            serverPaging: true,
                            serverSorting: true
                        },
                        rowTemplate: kendo.template($("#initeesListTemplate").html()),
                        sortable: true,
                        pageable: {
                            pageSize: 20,
                            pageSizes: [20, 50, 100, 200],
                            refresh: true,
                            messages: {
                                itemsPerPage: ""
                            }
                        },
                        columns: [{
                            headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_pAll' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_pAll'></label>",
                            width: "5%"
                        }, {
                            title: "Name",
                            field: "Name",
                            width: "50%"
                        }, {
                            title: "Member Type",
                            field: "InviteeType",
                            width: "15%"
                        }, {
                            title: "Date Of Birth",
                            field: "BirthDate",
                            width: "15%"
                        }, {
                            title: "Graduation Year",
                            field: "GraduationYear",
                            width: "15%"
                        },
                        {
                            title: "Position",
                            field: "PlayerPosition",
                            width: "15%"
                        }
                        ],
                    }
                    return attendeesList;
                },
                getProgramTypeDataSource: function ($scope, defaultValueName) {
                    //var programTypeDataSource = {
                    //    transport: {
                    //        read: function (e) {
                    //            API.get("/Scheduler/GetProgramTypeLookUp").then(function (data) {

                    //                if (defaultValueName == "TRYOUT") {
                    //                    var length = data.length;
                    //                    var objProType = '';
                    //                    for (var i = 0; i < length; i++) {
                    //                        if (data[i].ProgramTypeCode == "TRYOUT") {
                    //                            objProType = data[i];
                    //                            data.splice(i, 1)
                    //                            data.unshift(objProType);
                    //                        }
                    //                    }
                    //                    $scope.isTryoutFlag = true;
                    //                }
                    //                e.success(data);
                    //                $scope.programTypeDataSourceList = data;

                    //                $scope.filterProgramTemplate = data;
                    //                var programTemplateList = {
                    //                    ProgramTypeName: 'All',
                    //                    PBTemplateId: 0,
                    //                };

                    //                $scope.programTypeDataSourceList.unshift(programTemplateList);

                    //            }, function (data) {
                    //                e.error([]);
                    //            });
                    //        }
                    //    }
                    //}
                    //return programTypeDataSource;
                    $scope.programType_kOptions = {
                        dataTextField: "ProgramTypeName",
                        dataValueField: "ProgramTypeCode",
                        valuePrimitive: true,
                        dataSource: {
                            serverFiltering: false,
                            transport: {
                                read: function (e) {
                                    API.get("/Scheduler/GetProgramTypeLookUp").then(function (data) {
                                        if (defaultValueName == "TRYOUT") {
                                            var length = data.length;
                                            var objProType = '';
                                            for (var i = 0; i < length; i++) {
                                                if (data[i].ProgramTypeCode == "TRYOUT") {
                                                    objProType = data[i];
                                                    data.splice(i, 1)
                                                    data.unshift(objProType);
                                                }
                                            }
                                            $scope.isTryoutFlag = true;
                                        }
                                        e.success(data);
                                        $scope.programTypeDataSourceList = data;
                                        $scope.filterProgramTemplate = data;
                                        var programTemplateList = {
                                            ProgramTypeName: 'All',
                                            PBTemplateId: 0,
                                        };
                                        $scope.programTypeDataSourceList.unshift(programTemplateList);
                                    }, function (data) {
                                        e.error([]);
                                    });
                                }
                            }
                        }
                    };
                },
                getAgeLevelDataSource: function ($scope) {
                    API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
                        var length = data["AGEGROUP"].length;
                        var objAgeGroup = {};
                        var ageGroupList = data["AGEGROUP"];
                        for (var i = 0; i < length; i++) {
                            if (ageGroupList[i].Value == "All Ages") {
                                objAgeGroup = ageGroupList[i];
                                ageGroupList.splice(i, 1)
                                ageGroupList.unshift(objAgeGroup);
                            }
                        }
                        //e.success(data['AGEGROUP']);
                        $scope.ageLevelList = ageGroupList;
                        $scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
                        //$scope.inviteesAgeGroup = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
                        //$scope.inviteeFilter.AgeGroupIds = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : []; // temporarily disabled
                    });
                    return $scope.ageLevelList;
                },
                getProgramTemplateList: function ($scope) {
                    var programTemplateList = {
                        dataSource: {
                            schema: {
                                data: function (data) {
                                    var defEvtType = {
                                        PBTemplateId: null,
                                        PBTemplateName: 'None'
                                    };
                                    var data = data["ProgramTemplate"];
                                    data.unshift(defEvtType);
                                    return data;
                                },
                                total: function (data) {
                                    return data["Pagination"].TotalRecords;
                                }
                            },
                            transport: {
                                read: function (e) {
                                    var dir = "";
                                    var field = "";
                                    if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                        field = e.data.sort[0].field;
                                        dir = e.data.sort[0].dir;
                                    }
                                    var filterOptions = {
                                        OrganizationId: _orgId,
                                        PageNumber: e.data.page,
                                        PageSize: e.data.pageSize,
                                        Dir: dir,
                                        Field: field,
                                        SearchText: $scope.txtProgramTemplateSearch,//$scope._search["ProgramName"]
                                        AgeGroupId: $scope.AgeGroupId,
                                        ProgramTypeId: $scope.ProgramTypeId,
                                        UserId: (_isParent) ? _selectedChildUserId : 0
                                    };
                                    API.getWithParams('/programbuilder/GetLookup', filterOptions).then(function (data) {
                                        e.success(data["Data"]);
                                    });
                                }
                            },
                            pageSize: 20,
                            serverPaging: true,
                            serverSorting: true
                        },
                        rowTemplate: kendo.template($("#programTemplate").html()),
                        sortable: true,
                        pageable: true,
                        columns: [{
                            title: "Programs",
                            field: "PBTemplateName",
                            width: "35%"
                        },
                        {
                            title: "",
                            field: "",
                            width: "8%"
                        },
                        {
                            title: "Program Type",
                            field: "ProgramTypeName",
                            width: "8%"
                        }, {
                            title: "Age Level",
                            field: "AgeGroupsName",
                            width: "5%"
                        }],
                    }
                    return programTemplateList;
                },
                getTeamDataSource: function ($scope) {
                    //var teamDataSource = {
                    //    transport: {
                    //        read: function (e) {
                    //            API.get(getMyTeamsUrl).then(function (data) {
                    //                e.success(data.Data);
                    //                $scope.TeamDataSource1 = data.Data;
                    //            }, function (data) {
                    //                e.error([]);
                    //            });
                    //        }
                    //    }
                    //}
                    //return teamDataSource;
                    $scope.seasonTeam_kOptions = {
                        dataTextField: "SeasonTeamName",
                        dataValueField: "SeasonTeamId",
                        valuePrimitive: true,
                        dataSource: {
                            serverFiltering: false,
                            transport: {
                                read: function (e) {
                                    API.get(getMyTeamsUrl).then(function (data) {
                                        $scope.TeamDataSource1 = data.Data;
                                        e.success(data.Data);
                                    }, function (data) {
                                        e.error([]);
                                    });
                                }
                            }
                        }
                    };

                    $scope.seasonTeamOpponent_kOptions = {
                        dataTextField: "SeasonTeamName",
                        dataValueField: "SeasonTeamId",
                        valuePrimitive: true,
                        dataSource: {
                            serverFiltering: false,
                            transport: {
                                read: function (e) {
                                    if ($scope.ChangeInTeam) {
                                        API.get(getMyTeamsUrl).then(function (data) {
                                            var _opponentList = [];

                                            angular.forEach(data.Data, function (item, key) {
                                                var model = {
                                                    SeasonTeamId: item.SeasonTeamId,
                                                    SeasonTeamName: item.SeasonTeamName
                                                };
                                                _opponentList.push(model);
                                            });

                                            for (var i = 0; i < _opponentList.length; i++) {
                                                if (_opponentList[i].SeasonTeamId === $scope.ChangedTeamId) {
                                                    _opponentList.splice(i, 1);
                                                }
                                            }
                                            var model = {
                                                SeasonTeamId: -1,
                                                SeasonTeamName: "Other"
                                            };
                                            _opponentList.push(model);
                                            e.success(_opponentList);
                                        }, function (data) {
                                            e.error([]);
                                        });

                                    }
                                    else {
                                        API.get(getMyTeamsUrl).then(function (data) {
                                            var _opponentList = [];
                                            angular.forEach(data.Data, function (item, key) {
                                                var model = {
                                                    SeasonTeamId: item.SeasonTeamId,
                                                    SeasonTeamName: item.SeasonTeamName
                                                };
                                                _opponentList.push(model);
                                            });

                                            for (var i = 0; i < _opponentList.length; i++) {
                                                if (_opponentList[i].SeasonTeamId === $scope.ChangedTeamId) {
                                                    _opponentList.splice(i, 1);
                                                }
                                            }

                                            model = {
                                                SeasonTeamId: -1,
                                                SeasonTeamName: "Other"
                                            };
                                            _opponentList.push(model);
                                            e.success(_opponentList);
                                        }, function (data) {
                                            e.error([]);
                                        });
                                    }
                                }
                            }
                        }
                    };

                    $scope.seasonTeam_kMultiOptions = {
                        serverFiltering: false,
                        transport: {
                            read: function (e) {

                                localStorage.seasonTeam_kMultiOptionsLoading = true;
                                API.get(getMyTeamsUrl).then(function (data) {
                                    $scope.TeamDataSource1 = data.Data;
                                    localStorage.seasonTeam_kMultiOptionsLoading = false;
                                    e.success(data.Data);
                                }, function (data) {
                                    localStorage.seasonTeam_kMultiOptionsLoading = false;
                                    e.error([]);
                                });
                            }
                        }
                    };
                },
                getEventListDataSource: function (eventMetaId) {
                    var getEventList = {
                        EventList: [],
                    };
                    if (eventMetaId > 0 && eventMetaId != '') {
                        API.get("/Scheduler/GetEventNoteList/" + eventMetaId + "/" + global.userTimezoneOffset).then(function (data) {
                            if (data && data['Data']) {
                                getEventList.EventList = data['Data'];
                            }

                        });
                    }
                    return getEventList;
                },
                getIsPrivateEvent: function (isPrivateEvent) {
                    if (isPrivateEvent) {
                        isPrivateFunction();
                    }
                    else {
                        $("#organizationEvent").data("kendoMobileSwitch").enable(true);
                        $("#teamEventId").data("kendoMobileSwitch").enable(true);
                        $("#allPlayerInvitees").data("kendoMobileSwitch").enable(true);
                        $("#privateEvent").val(false);
                        $("#privateEvent").addClass("isPrivate");
                    }
                },
                //onChange recurrence dropdown
                onCreateIndividualEventChange: function ($scope, rule) {
                    // to clear list save by calling function viewEventRecurrenceDates()
                    try {
                        $scope.RecurrenceEventDate = [];
                    } catch (e) {
                        console.log(e);
                    }

                    var createIndividualEvtSwitch = $("#createIndividualEvent").data("kendoMobileSwitch");
                    var endOnNeverObj = $(".k-recur-view .k-edit-field").last().find('.k-reset > li:nth-child(1)');
                    var endOnAfterObj = $(".k-recur-view .k-edit-field").last().find('.k-reset > li:nth-child(2)');
                    var isFreqChanged = false;
                    if (!rule) {
                        newFrequency = "";
                        isFreqChanged = (oldFrequency !== newFrequency);
                        $scope.showHideInvidualEventCheckBox = false;
                        createIndividualEvtSwitch.check(false);
                        createIndividualEvtSwitch.trigger('change');
                    }
                    else {
                        newFrequency = rule.split(";")[0].split("=")[1];
                        isFreqChanged = (oldFrequency !== newFrequency);
                        $scope.showHideInvidualEventCheckBox = true;
                        // always hide endOnNever
                        endOnNeverObj.attr('style', 'display: none !important');
                        if (isFreqChanged) {
                            $('.k-recur-end-until').trigger('click');
                        }
                        // createIndividualEvtSwitch.check(true);
                        createIndividualEvtSwitch.enable(true);
                        createIndividualEvtSwitch.trigger('change');
                        endOnAfterObj.attr('style', 'display: table !important'); // for next push...
                        // endOnAfterObj.attr('style', 'display: none !important'); //current on live date on pushed 5/2/2017 for fixing.
                    }
                    oldFrequency = newFrequency;
                },
                // onChange CreateIndividualEvent switch
                handleCreateIndividualCheckbox: function ($scope, rule, isCopy) {

                    try {
                        $scope.RecurrenceEventDate = [];
                    } catch (e) {
                        console.log(e);

                    }
                    var endOnNeverObj = $(".k-recur-view .k-edit-field").last().find('.k-reset > li:nth-child(1)');
                    var endOnAfterObj = $(".k-recur-view .k-edit-field").last().find('.k-reset > li:nth-child(2)');
                    if (!rule) {
                        $scope.showHideInvidualEventCheckBox = false;
                    }
                    else {
                        var isIndividualChecked = $('#createIndividualEvent').prop('checked');
                        $scope.showHideInvidualEventCheckBox = true;
                        endOnNeverObj.attr('style', 'display: none !important');

                        if (isIndividualChecked) {
                            endOnAfterObj.attr('style', 'display: none !important');
                            $('.k-recur-end-until').trigger('click');
                        }
                        else {
                            endOnAfterObj.attr('style', 'display: table !important');
                        }
                    }
                },
                getProgramTemplate: function (programTypeId, ageLevelId) {
                    var programTemplate = {
                        optionLabel: "",
                        transport: {
                            read: function (e) {
                                API.get("/Scheduler/ProgramTemplateLookUp?OrganizationId=" + _orgId + "&AgeGroupId=" + ageLevelId + "&ProgramTypeId=" + programTypeId).then(function (data) {
                                    e.success(data);
                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    };
                    return programTemplate;
                },
                getWhoAreSigningList: function ($scope, sliderId, callback) {

                    API.get("/Scheduler/GetEventAttendingPeople?eventMetaId=" + $scope._signUpRequired.EventMetaId + "&userTimeZone=" + global.userTimezoneOffset).then(function (data) {
                        $scope.SignUpRequiredList = data;
                        $scope.baseURL = apiBaseURL;

                        if (data && data.ATTENDEES && data.ATTENDEES.length) {
                            $scope._noOfAttendingPlayer = global.getMatchedCountByProperty(data.ATTENDEES, "UserType", "PL");
                            $scope._noOfAttendingCoach = global.getMatchedCountByProperty(data.ATTENDEES, "UserType", "CO");
                        }
                        else {
                            $scope._noOfAttendingPlayer = 0;
                            $scope._noOfAttendingCoach = 0;
                        }

                        if (sliderId) {
                            //$('#' + sliderId).modal('show');
                            global.slideModalShow('#' + sliderId, '.page-header', 'M');
                        }
                        else {
                            $('#sign_up_required').modal('show');
                        }

                        if (callback) {
                            callback();
                        }
                    });
                    return $scope.SignUpRequiredList;
                },
                getWhoAreAttending: function ($scope, isAllInvites) {
                    API.get("/Scheduler/GetEventAttendanceList/" + $scope._signUpRequired.EventMetaId + "?" + "includeAllInvitees=" + isAllInvites).then(function (data) {
                        $scope.PlayerAttancceList = data;
                        $scope.baseURL = apiBaseURL;
                        $('#attendaceViewModel').modal('show');
                        setTimeout(function () {
                            global.overlayFix('#attendaceViewModel');
                        }, 500);
                    });
                    return $scope.PlayerAttancceList;
                },
                getWhoAreAttendingNew: function ($scope, isAllInvitees, filterWaitingList, filterInterestedList) {
                    $scope._completeTotalAttendance = 0;
                    if (!isAllInvitees) {
                        isAllInvitees = false;
                        $('#checkBoxForAllAttending').attr('checked', false);
                    }
                    var acceptTypeFilter = "";
                    if (filterWaitingList) {
                        if (acceptTypeFilter.length) {
                            acceptTypeFilter += ",";
                        }
                        acceptTypeFilter += "W";
                    }
                    if (filterInterestedList) {
                        if (acceptTypeFilter.length) {
                            acceptTypeFilter += ",";
                        }
                        acceptTypeFilter += "I";
                    }

                    API.get("/Scheduler/GetEventAttendanceListNew/" + $scope._signUpRequired.EventMetaId + "/" + isAllInvitees + "?acceptType=" + acceptTypeFilter).then(function (data) {
                        $scope.PlayerAttancceList = data;
                        var c = 0;
                        if ($scope.PlayerAttancceList && $scope.PlayerAttancceList.EventAttendance.length) {
                            //angular.forEach($scope.PlayerAttancceList.EventAttendance, function (item, key) {
                            //    if (item.AttendanceFlag) {
                            //        c += 1;
                            //    }
                            //});
                            c = $scope.PlayerAttancceList.EventAttendance.length;
                            $scope._noOfAttendingPlayer = global.getMatchedCountByProperty($scope.PlayerAttancceList.EventAttendance, "UserType", "PL");
                            $scope._noOfAttendingCoach = global.getMatchedCountByProperty($scope.PlayerAttancceList.EventAttendance, "UserType", "CO");

                        } else {
                            $scope._noOfAttendingPlayer = 0;
                            $scope._noOfAttendingCoach = 0;
                        }

                        $scope._completeTotalAttendance = c;
                        $scope.baseURL = apiBaseURL;
                        $('#attendaceViewModel').modal('show');
                        setTimeout(function () {
                            $(".chkTakeAttendance").prop("checked", false);
                        }, 299);
                        setTimeout(function () {
                            global.overlayFix('#attendaceViewModel');
                        }, 500);
                    });
                    return $scope.PlayerAttancceList;
                },
                getInviteeListByStatus: function ($scope) {
                    API.get("/Scheduler/GetEventAttendanceListNew/" + $scope._signUpRequired.EventMetaId + "/false?acceptType=I,W").then(function (data) {
                        if (data) {
                            $scope.inviteeListByStatus = data.EventAttendance;
                        }
                    });
                },
                joinEvent: function ($scope, joinType, storeNewSport, eventMetaId) {

                    //Validate cases here if necessary

                    var messageType = '';
                    switch (joinType) {
                        case "A":
                            messageType = 'Are you sure you want to attend this event?';
                            break;
                        case "S":
                            messageType = 'Are you sure you want to sign up for this event?';
                            break;
                        case "W":
                            messageType = 'Are you sure you want to sign up for waiting list?';
                            break;
                        case "I":
                            messageType = 'Are you sure you are interested in this event?';
                            break;
                        default:
                            break;
                    }

                    dialogService.showDialog('Confirmation', messageType).then(function () {
                        //yes
                        var signupUrl = "", saveObj = {};

                        if ($scope._eventDetail.IsSeriesIndividual === true && joinType !== 'I') {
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
                                UserId: (_isParent) ? _selectedChildUserId : localStorage["_UserId"]
                            };
                        }
                        else {
                            signupUrl = "/Scheduler/EventSignupUpdate";
                            saveObj = {
                                EventMetaId: $scope._signUpRequired.EventMetaId,
                                AcceptType: joinType,
                                UserId: (_isParent) ? _selectedChildUserId : localStorage["_UserId"]
                            };
                        }

                        API.post(signupUrl, JSON.stringify(saveObj)).then(function (data) {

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

                            if (storeNewSport === true) {
                                API.get('/Profile/GetPlayerSportsJson').then(function (data) {
                                    if (data && data.Data) {
                                        try {
                                            localStorage["_PlayerSports"] = JSON.stringify(data.Data.SportsList);
                                            global.setSportsStorage();
                                            location.reload();
                                        } catch (e) {
                                            localStorage["_PlayerSports"] = '';
                                        }
                                    }
                                });
                            }

                            //refresh event data
                            scheduler.refreshEventDetail($scope._eventDetail.EventMetaId, $scope);
                            if (_isCoach) {
                                scheduler.checkJoinWithNewOrgSignupAndResetRole($scope._eventDetail.OwnerOrganizationId);
                            }
                        });
                    });

                },
                joinEventForPE: function ($scope, storeNewSport) {

                    //Validate cases here if necessary
                    var joinType = 'A';
                    var saveObj = {
                        EventMetaId: $scope._signUpRequired.EventMetaId,
                        AcceptType: joinType,
                        UserId: localStorage["_UserId"]
                    };

                    if ($scope._eventDetail.EventAcceptedFlag) {
                        $('#radOnlyEvent').modal('hide');
                        $scope.$broadcast('eventIdForProgramExecute', $scope._eventDetail.EventMetaId);
                    }
                    else {
                        API.post("/Scheduler/EventSignupUpdate", JSON.stringify(saveObj), { ShowSuccessMessage: false }).then(function (data) {
                            $scope._eventDetail.AcceptType = joinType;
                            $scope._eventDetail.EventAcceptedFlag = true;
                            if ($scope.availableSeats <= 0) {
                                $scope.availableSeats = 0;
                            }
                            $('#radOnlyEvent').modal('hide');
                            $scope.$broadcast('eventIdForProgramExecute', $scope._eventDetail.EventMetaId);
                        });
                    }

                    setTimeout(function () {
                        if (storeNewSport === true) {
                            API.get('/Profile/GetPlayerSportsJson').then(function (data) {
                                if (data && data.Data) {
                                    try {
                                        localStorage["_PlayerSports"] = JSON.stringify(data.Data.SportsList);
                                        global.setSportsStorage();
                                        location.reload();
                                    } catch (e) {
                                        localStorage["_PlayerSports"] = '';
                                    }
                                }
                            });
                        }
                    }, 500);

                },
                cancelEvent: function ($scope, joinType, userId, eventMetaId) {

                    if (eventMetaId && eventMetaId !== '0') {
                        $scope._signUpRequired.EventMetaId = eventMetaId;
                    }

                    //dialogService.showDialog('Confirmation', 'Are you sure you want to cancel your signup?').then(function () 
                    if (confirm("Are you sure you want to cancel sign up for this event?")) {
                        //yes
                        $scope._signUpRequired.SignedUp = false;
                        if (userId && userId !== '0') {
                            $scope._signUpRequired.UserId = userId;
                        }
                        else {
                            $scope._signUpRequired.UserId = 0;
                        }
                        if (_isParent) {
                            $scope._signUpRequired.UserId = _selectedChildUserId;
                        }
                        API.post("/Scheduler/EventCancelSignup", JSON.stringify($scope._signUpRequired)).then(function (data) {

                            $scope._eventDetail.EventAcceptedFlag = false;
                            $scope._eventDetail.AcceptType = tempAcceptType;
                            $scope._eventDetail.SignupCount = $scope._eventDetail.SignupCount - 1;
                            $scope.availableSeats = $scope._eventDetail.MaxMemberAllowed - $scope._eventDetail.SignupCount;
                            if ($scope.availableSeats <= 0) {
                                $scope.availableSeats = 0;
                            }

                            //callback for PE
                            if ($scope._eventDetail._peCallback) {
                                $scope._eventDetail._peCallback();
                            }
                            else {
                                //refresh event data
                                scheduler.refreshEventDetail($scope._eventDetail.EventMetaId, $scope);
                            }

                            if (userId && userId !== '0') {
                                scheduler.getWhoAreSigningList($scope);
                            }
                        });
                    }
                    //, function() {
                    //                   //no
                    //               });
                },
                cancelEventOld: function ($scope, joinType) {
                    if (confirm('Are you sure you want to cancel your sign up?')) {
                        $scope._signUpRequired.SignedUp = false;
                        API.post("/Scheduler/EventCancelSignup", JSON.stringify($scope._signUpRequired)).then(function (data) {
                            if (joinType == 1) {
                                $('#seatsAvailable').text($('#seatsAvailable').text());
                                $('#signUpEvent').show();
                                $('#CancelsignUpEvent').hide();
                            }
                            else {
                                $('#btnYes').show();
                                $('#btnNo').hide();
                            };
                            $scope._eventDetail.SignupCount = $scope._eventDetail.SignupCount + 1;
                            $scope.availableSeats = $scope._eventDetail.MaxMemberAllowed - $scope._eventDetail.SignupCount;
                            if ($scope.availableSeats <= 0) {
                                $scope.availableSeats = 0;
                            }
                            $scope._eventDetail.EventAcceptedFlag = false;
                            $scope._eventDetail.AcceptType = "";
                            if ($scope.showBtnSignUpForAdmin !== true) {
                                $scope.isProgramExecuteEnabled = false;
                            }

                        });
                    }
                },
                allSeriesSignup: function ($scope, joinType) {
                    $scope._signUpRequired.SignedUp = true;
                    if (confirm('Are you sure you want to sign up all series ?')) {
                        API.post("/Scheduler/SeriesSignup", JSON.stringify($scope._signUpRequired)).then(function (data) {
                            $('#btnAlleriesSignup').hide();
                            $('#btnCancelAlleriesSignup').show();
                        });
                    }
                },
                tackAttendance: function ($scope, eventMetaId) {
                    $scope.attendanceList = {
                        EventMetaId: '',
                        EventAttendance: [],
                    }
                    $scope.attendanceList.EventMetaId = eventMetaId;
                    $scope.attendanceList.EventAttendance = [];
                    angular.forEach($scope.PlayerAttancceList.EventAttendance, function (obj, key) {
                        if (obj.AttendanceFlag) {
                            $scope.attendanceList.EventAttendance.push({ EventInviteesId: obj.EventInviteesId, UserId: obj.UserId })
                        }
                    });
                    API.post("/Scheduler/SaveEventAttendance", JSON.stringify($scope.attendanceList)).then(function (data) {
                        //increase signup count
                        $scope._eventDetail.SignupCount = $scope.attendanceList.EventAttendance.length;
                        try {
                            sharedEventDataService.setFieldValue("SignupCount", $scope._eventDetail.SignupCount);
                        } catch (e) {
                        }
                        $('#attendaceViewModel').modal('hide');
                        if ($scope._eventDetail._peCallback) {
                            $scope._eventDetail._peCallback();
                        }

                    });
                },
                //importance level class
                getAddImportanceClass: function (val) {
                    if (val == "") {
                        if ($('#radiocb :checked').val() == "H") {
                            $('.highImpportance').addClass('active');
                            $('.lowImpportance').removeClass('active');
                        }
                        else if ($('#radiocb :checked').val() == "L") {
                            $('.lowImpportance').addClass('active');
                            $('.highImpportance').removeClass('active');
                        }
                        else {
                            $('.highImpportance').removeClass('active');
                            $('.lowImpportance').removeClass('active');
                        }
                    }
                    else {
                        if (val == "H") {
                            $('.highImpportance').addClass('active');
                            $('.lowImpportance').removeClass('active');
                        }
                        else if (val == "L") {
                            $('.lowImpportance').addClass('active');
                            $('.highImpportance').removeClass('active');
                        }
                        else {
                            $('.highImpportance').removeClass('active');
                            $('.lowImpportance').removeClass('active');
                        }
                    }
                },
                getScriptFunction: function () {
                    $("#scheduler").on("click", ".edit-event", function () {
                        var dataItem = scheduler.occurrenceByUid($(this).data("uid"));
                        scheduler.editEvent(dataItem);
                    });
                    $("#scheduler").on("click", ".k-link", function () {
                        $('.k-state-default k-view-my agenda k-link').addClass("tesColro");
                    });
                    $(document).on("click", "#newEvent", function () {
                        $scope.schedulerOption.addEvent({});
                    });
                    $(".clickhereTabScheduled").click(function () {
                        $(".boxWrapper .thisTab").hide();
                        $(".clickhereTabScheduledcont").show();
                        $('.current').removeClass('current');
                        $(this).addClass('current');
                    });
                    $(".clickhereTabHistory").click(function () {
                        $(".boxWrapper .thisTab").hide();
                        $(".clickhereTabHistorycont").show();
                        $('.current').removeClass('current');
                        $(this).addClass('current');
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
                    $(document).on("click", "#clickTabFeeNDiscount", function (e) {
                        $(".thisTabs").hide();
                        $(".TabFeeNDiscount").show();
                        $('.currents').removeClass('currents');
                        $(this).addClass('currents');
                    });
                    $(document).on("click", "#clickTabGroupedEvent", function (e) {
                        $(".thisTabs").hide();
                        $(".TabGroupedEvent ").show();
                        $('.currents').removeClass('currents');
                        $(this).addClass('currents');
                    });
                    //function expandingDiv(id) {
                    //    viewAllFlag = false;
                    //    var id = id;
                    //    if ($(id).find('.added-invities-section').height() > 150) {
                    //        $(id).find('.added-invities-section-toggle').css({ 'display': 'block' });
                    //        viewAllFlag = true;
                    //    }
                    //    else {
                    //        $(id).find('.added-invities-section-toggle').css({ 'display': 'none' });
                    //        viewAllFlag = false;
                    //    }
                    //    $(id).find('.added-invities-section-toggle').on('click', function () {
                    //        var addedInvitiesSectionHeight = $(id).find('.added-invities-section').height();
                    //        if (viewAllFlag) {
                    //            $(id).find('.added-invities-wrapper').css({ 'height': addedInvitiesSectionHeight + 15 });
                    //            $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
                    //            viewAllFlag = false;
                    //            console.log(id + ' , ' + viewAllFlag);

                    //        }
                    //        else {
                    //            $(id).find('.added-invities-wrapper').css({ 'height': 150 });
                    //            $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-up').addClass('fa-chevron-circle-down');
                    //            viewAllFlag = true;
                    //            console.log(id + ' , ' + viewAllFlag);

                    //        }
                    //    });
                    //    console.log(id);
                    //};

                    function divExpand(id) {
                        var id = id;
                        if ($(id).find('.added-invities-section').height() > 170) {
                            $(id).find('.added-invities-section-toggle').css({ 'display': 'block' });
                            $(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                        }
                        else {
                            $(id).find('.added-invities-section-toggle').css({ 'display': 'none' });
                            $(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                        }
                        $(id).find('.added-invities-section-toggle').on('click', function () {
                            var addedInvitiesSectionHeight = $(id).find('.added-invities-section').height();
                            if ($(this).find('i.fa').hasClass('fa-chevron-circle-down')) {
                                $(id).find('.added-invities-wrapper').css({ 'height': addedInvitiesSectionHeight + 15 });
                                $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
                            }
                            else {
                                $(id).find('.added-invities-wrapper').css({ 'height': 170 });
                                $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-up').addClass('fa-chevron-circle-down');
                            }
                        });
                    };

                    $(document).on('click', '#clickTabInvitees', function (e) {
                        setTimeout(function () {
                            divExpand('#firstpopup');
                        }, 1000);
                    });
                    $(document).on('click', '#addinvitieslistiner', function (e) {
                        setTimeout(function () {
                            divExpand('#secondpopup');
                        }, 1000);
                    });
                    $(document).on('click', '#inviteesSettingCloseBtn , #inviteesSetting .save-edit', function () {
                        $('#secondpopup .added-invities-section-toggle').unbind('click');
                    });
                    $(document).on('click', 'body', function () {
                        if ($('#firstpopup').find('.added-invities-section').height() > 170) {
                            $('#firstpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
                            $('#firstpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                        }
                        else {
                            $('#firstpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
                            $('#firstpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                        }

                        if ($('#secondpopup').find('.added-invities-section').height() > 170) {
                            $('#secondpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
                            $('#secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                        }
                        else {
                            $('#secondpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
                            $('#secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                        }
                    });
                },
                //Search event by event title
                getEventListFilterByEventTitle: function ($scope) {
                    $scope.queryPram.txtSearchName = $scope.txtSearch;
                    $scope.queryPram.UserTimeZone = global.userTimezoneOffset;
                    $scope.queryPram.organizationId = _orgId;
                    // $scope.queryPram.seasonId = _seasonId;
                    $scope.queryPram.seasonId = 0;
                    API.getWithParams("/Scheduler/GetEventTitleList", $scope.queryPram).then(function (data) {
                        if (data && data['Data']) {
                            $scope.EventTitleList = data['Data'];
                        }
                        $scope.initialScheduler = "true";
                        $('#defaultSceduler').hide();
                        $('#bakcToscheduler').show();
                        $('#serchResult').show();
                    });
                    return $scope.EventTitleList;
                },
                getGradYearLookup: function ($scope) {
                    $scope.gradYearLookup = [];
                    var currentYear = (new Date()).getFullYear();
                    for (var i = currentYear - 5; i < currentYear + 20; i++) {
                        $scope.gradYearLookup.push({ Id: i, Value: i });
                    }
                },
                getSurveyList: function ($scope) {
                    //Survey/GetSurveyListSelect/{organizationId}/{surveyId}
                    $scope.tempSurveyLookup = [];
                    $scope.surveyDataSource = {
                        optionLabel: "",
                        transport: {
                            read: function (e) {
                                //orgId/surveyId
                                API.get('/Survey/GetSurveyListSelect/' + _orgId + '/0').then(function (data) {
                                    $scope.tempSurveyLookup = data.Data;
                                    e.success(data.Data);
                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    };
                },
                cloneEvent: function (evt, scope) {

                    evt.EventMetaGuid = "";
                    evt.eventMetaId = 0;
                    evt.createdOn = null;
                    evt.createdBy = null;
                    evt.updatedOn = null;
                    evt.updatedBy = null;
                    evt.isSeriesIndividual = false;
                    evt.SelectedSeasionId = '';
                    scope.selectedSeasionId = 0;
                    if (!isAddInIndividualSeries) {
                        evt.title = evt.title + ' - copy';
                        if (evt.invitees && evt.invitees.length > 0 || evt.emailInvitees && evt.emailInvitees.length > 0 || evt.eventCoaches && evt.eventCoaches.length > 0) {
                            schedulerdialogServiceDDL
                                .showDialog('Copy event', 'Do you want to copy the invitees also?')
                                .then(function (selectedSeasionId) {
                                    // if yes
                                    evt.SelectedSeasionId = selectedSeasionId;
                                    scope.selectedSeasionId = selectedSeasionId;
                                }, function (selectedSeasionId) {
                                    evt.SelectedSeasionId = '';
                                    scope.selectedSeasionId = selectedSeasionId;
                                    evt.invitees = [];
                                    scope.invitessListPush = [];
                                    scope.orginalInviteesNameList = [];
                                    scope.attendeesIdList = [];
                                });
                        } else {
                            schedulerdialogServiceDDL
                                .showDialog('Copy event', '')
                                .then(function (selectedSeasionId) {
                                    // if yes
                                    evt.SelectedSeasionId = selectedSeasionId;
                                    scope.selectedSeasionId = selectedSeasionId;
                                }, function (selectedSeasionId) {
                                    evt.SelectedSeasionId = '';
                                    scope.selectedSeasionId = selectedSeasionId;
                                    evt.invitees = [];
                                    scope.invitessListPush = [];
                                    scope.orginalInviteesNameList = [];
                                    scope.attendeesIdList = [];
                                });
                        }
                    }
                },
                getLookupsForCoach: function ($scope) {
                    $scope._isAdminCoachToShowPP = false;
                    if (!_isCoach) {
                        return;
                    }



                    var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                    var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null);
                    if (org && org.RoleName === 'Org_Admin') {
                        $scope._isAdminCoachToShowPP = true;
                    } else {
                        $scope._isAdminCoachToShowPP = false;
                    }
                    //Get Season lookup list by state
                    $scope.tempSeasonLookup = [];
                    $scope.seasonDataSource = {
                        optionLabel: "",
                        transport: {
                            read: function (e) {
                                API.get('/Organization/GetOrgSeasonBySeasonState/' + _orgId + '/CURRENT,FUTURE').then(function (data) {
                                    $scope.tempSeasonLookup = data.Data;
                                    e.success(data.Data);
                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    };
                    //Get Survey lookup list
                    $scope.tempSurveyLookup = [];
                    $scope.surveyDataSource = {
                        optionLabel: "",
                        transport: {
                            read: function (e) {
                                //orgId/surveyId
                                API.get('/Survey/GetSurveyListSelect/' + _orgId + '/0').then(function (data) {
                                    $scope.tempSurveyLookup = data.Data;
                                    e.success(data.Data);
                                }, function (data) {
                                    e.error([]);
                                });
                            }
                        }
                    };
                    $scope.onProgramTypeChange = function (programTypeCode) {
                        if (programTypeCode === 'TRYOUT') {
                            $scope.isTryoutFlag = true;
                            $scope.evtModel.CheckAttendance = true;
                        }
                        else {
                            $scope.evtModel.CheckAttendance = false;
                            $scope.isTryoutFlag = false;
                        }
                    };
                    $scope.locationKendoOptions = {
                        filter: "contains",
                        //valuePrimitive: true,
                        dataSource: {
                            serverFiltering: false,
                            transport: {
                                read: function (e) {
                                    //API.get("/Location/GetLocations/" + _orgId).then(function (data) {
                                    //    $scope._eventLocationLookup = data.Data;
                                    //    e.success(data.Data);
                                    //}, function (data) {
                                    //    e.error([]);
                                    //});
                                    API.get("/Location/GetOrgEventLocationList/" + _orgId).then(function (data) {
                                        $scope._eventLocationLookup = data.Data;
                                        e.success(data.Data);
                                    }, function (data) {
                                        e.error([]);
                                    });
                                }
                            }
                        },
                        dataTextField: "DisplayName",
                        dataValueField: "LocationId",
                        optionLabel: "Select a location..",
                        template: "<div class='secheduler-location-section'>" +
                            "<span>{{dataItem.LocationName}}</span>" +
                            "<span ng-if='dataItem.City' class='shcedulerLocationOptionAddrs'>{{dataItem.City}}, {{dataItem.StateName}}</span>" +
                            "<span ng-if='dataItem.OrganizationName' class='shcedulerLocationOptionAddrs'>{{dataItem.OrganizationName}}</span>" +
                            "</div>"
                    };

                                       
                    $scope.showHide = function () {
                        $("table.k-scheduler-dayview tbody tr:first-child").toggle();
                        $("table.k-scheduler-weekview tbody tr:first-child").toggle();
                        //$("table.k-scheduler-coachview tbody tr:first-child").toggle();

                        if (localStorage.showHide || localStorage.showHide === 'false') {
                            $scope.scheduler.dataSource.read();
                            //$scope.toggleText = "Hide All Day Event";
                        }
                        if ($("table.k-scheduler-dayview tbody tr:first-child").is(':visible') === true || $("table.k-scheduler-weekview tbody tr:first-child").is(':visible') === true) {
                            localStorage.showHide = true;
                        }
                        else {
                            localStorage.showHide = false;
                        }
                    };

                    $scope.$watch('toggle', function () {
                        setTimeout(function () {
                            if ($("table.k-scheduler-dayview tbody tr:first-child").is(':visible') === true || $("table.k-scheduler-weekview tbody tr:first-child").is(':visible') === true) {
                                $scope.toggleText = 'Hide All Day Event';
                            }
                            else {
                                $scope.toggleText = 'Show All DAy Event';
                            }
                        }, 800);
                    });

                    $scope.addLocation = function () {
                        $scope.$broadcast('openLocationEntrySlider', {});
                    };
                    $scope.addProgramTypeCode = function (eventTypeId) {
                        if (eventTypeId !== null && $scope.eventTypeDataSource1) {
                            var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", eventTypeId, "LookUpName");
                            $scope.showHideProgramType = false;
                            //$scope.isEventServiceOrProductType = false;
                            $scope.tournamentFlag = false;
                            if (lookUpName === "program") {
                                $scope.showHideProgramType = true;
                                $scope.tournamentFlag = true;
                            } else {
                                $scope.programTemplateId = '';
                            }
                            if (lookUpName === "tournament") {
                                $scope.tournamentFlag = true;
                            }
                            if (lookUpName === "hitterhandicap") {
                                $scope.hitterHandicapFlag = true;
                            }
                            if (lookUpName === "services" || lookUpName === "products") {
                                $scope.isEventServiceOrProductType = true;
                                $scope.PublicEventModel.IsPublicEvent = true;
                            }
                            else {
                                $scope.isEventServiceOrProductType = false;
                                $scope.PublicEventModel.IsPublicEvent = false;
                            }
                        }
                    };


                    $scope.goToTryoutViewPage = function (eventId, eventTitle, startDate) {
                        //location.assign(baseURL + '/admin-c#/registrant?id=' + eventId + '&name=' + eventTitle);
                        $scope.$broadcast('openRegistrantPage', { EventMetaId: eventId, Title: eventTitle, TryoutData: startDate });
                    };


                    //$scope.hitterAndHandicapEvent = function (eventId, eventTitle, startDate, FeeAmount, IsSingUpRequred) {
                    //    $scope.$broadcast('openHitterHandicapPage', { EventMetaId: eventId, Title: eventTitle, TryoutData: startDate, FeeAmount: FeeAmount, IsSingUpRequred: IsSingUpRequred });
                    //};

                    $scope.openAttendenceContractOfferSlider = function (tryoutId, isCheckAttendanceTrue, callBackFun) {
                        $scope.$broadcast('openAttendenceContractOfferSlider', { TryOutId: tryoutId, IsCheckAttendanceFlag: isCheckAttendanceTrue }, callBackFun);
                    };
                    $scope.openEvaluationPage = function (eventId, eventTitle, startDate, isCheckAttendanceTrue) {

                        $scope.$broadcast('openEvaluationPage', {
                            EventMetaId: eventId,
                            Title: eventTitle,
                            TryoutDate: startDate,
                            IsCheckAttendanceFlag: isCheckAttendanceTrue
                        });
                    };

                    $scope.executeEvaluationFromOnlyTryout = function (data, calBackFun) {
                        $scope.$broadcast('openPlayersListSlider', data, calBackFun);
                    };

                    $scope.reloadRegistrantGridFromParent = function () {
                        $scope.$broadcast('reloadRegistrantGridFromParent', {});
                    };
                    $scope.previewProgram = function (pbTemplateId) {
                        $scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
                    };
                    $scope.gotoEventPublicURL = function (Guid, EventMetaId) {
                        var url = baseURL + '/Web/JoinEvent?confirm=&guid=' + Guid + '&&iid=' + EventMetaId;
                        var win = window.open(url);
                        win.focus();
                    };
                    $scope._viewSurveyReport = function (eventMetaId, surveyId, eventTitle) {

                        $scope.$broadcast('ViewSurveyReport', { SurveyId: surveyId, EventMetaId: eventMetaId, EventTitle: eventTitle });
                    };

                    //Discount
                    $scope._addDiscountCoupons = function () {

                        $scope.$broadcast("OpenDiscountSlider", $scope._discountListPush);
                    };

                    $scope.$on("CopyDiscountCoupons", function (evt, res) {
                        $scope._discountListPush = angular.copy(res);
                    });

                    $scope.removeDiscount = function (item) {
                        var index = global.getMatchedIndexByObject($scope._discountListPush, 'DiscountId', item.DiscountId)
                        if (index > -1) {
                            $scope._discountListPush.splice(index, 1);
                            $('#discount' + item.index).prop('checked', false);
                        }
                    };
                    //End Discount

                    var getPositionList = function () {
                        API.get("/SportsType/GetSportPositions/" + _sportsID).then(function (data) {
                            $scope.positionList = data;
                        });
                    }; getPositionList();

                    var getProgramType = function () {
                        API.get("/Scheduler/GetProgramTypeLookUp").then(function (data) {
                            $scope.programTypeList = data;
                            defaultProgramTypeCode = $scope.programTypeList[0].ProgramTypeCode;
                        }, function (data) {

                        });
                    }; getProgramType();

                    var getEventTypePreLoad = function () {

                        var model = {
                            SportsId: _sportsID,
                            OrganizationId: _orgId
                        };
                        API.getWithParams("/EventType/GetEventTypesV2", model).then(function (data) {
                            $scope.eventTypeListPreLoaded = data['Data'];
                            $scope.isEventServiceOrProductType = false;
                        });
                    };
                    getEventTypePreLoad();

                    setTimeout(function () {
                      
                        if (localStorage.showHide && (localStorage.showHide === true || localStorage.showHide === "true")) {
                            $("table.k-scheduler-dayview tbody tr:first-child").show();
                            $scope.toggleText = "Hide All Day Event";
                        }
                        else {
                            $("table.k-scheduler-dayview tbody tr:first-child").hide();
                            $scope.toggleText = "Show All Day Event";
                        }
                    }, 100);

                    //if (localStorage._EventTypeList && localStorage._EventTypeList != null && localStorage._EventTypeList != 'null') {
                    //    var data = JSON.parse(localStorage._EventTypeList);
                    //    $scope.eventTypeListPreLoaded = data;
                    //} else {
                    //    getEventTypePreLoad();
                    //}

                    //$scope.gotoGameRoster = function (id, rId, seasonTeamId, teamRosterStatus) {
                    //    //closing the previously opened scheduler slider
                    //    global.slideModalShow('#TestSchedularSlider', '.page-header', 'L');
                    //    if (id == 0) {
                    //        id = rId;
                    //    }
                    //    if (!seasonTeamId) {
                    //        alert('Please assign a team for this event.');
                    //    }
                    //    else if (teamRosterStatus !== 'A') {
                    //        alert('Team roster is not aprroved yet! Please approve it first.');
                    //    }
                    //    else {
                    //        var sportsTemplateName = '';
                    //        if ($scope._sportsName == 'soccer') {
                    //            sportsTemplateName = 'soccer';
                    //        }                            
                    //        var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId;
                    //        $location.url(redirect);
                    //    }
                    //};
                    $scope._viewGroupMembers = function (item) {
                        var orgId = item.ID.split(":")[0];
                        $scope.$broadcast("OpenGroupMemberListSlider", { OrgGroupId: orgId, OrgGroupName: item.Name });
                    };

                    $scope.selectProgramTemplate = function (item) {
                        var AgeGroupName = '';
                        //if (item.PBTemplateName == "None") {
                        //    item.PBTemplateName = '';
                        //}
                        //else {
                        //    AgeGroupName = global.getMatchedPropertyById($scope.ageLevelList, $scope.AgeGroupId, 'Value');
                        //    AgeGroupName = "(" + AgeGroupName + ")";
                        //};
                        //$scope.programTemplateName = item.PBTemplateName + AgeGroupName
                        //$scope.programTemplateId = item.PBTemplateId;
                        var configs = {
                            'z-index': '10080'
                        };
                        if (cProgramTemplateId > 0) {
                            if (cProgramTemplateId !== item.PBTemplateId) {
                                dialogService.showDialog('warning !', 'if you change the program template, previous data of activites is removed. Do you want to continue?')
                                    .then(function () {
                                        if (item.PBTemplateName == "None") {
                                            item.PBTemplateName = '';
                                        }
                                        else {
                                            AgeGroupName = global.getMatchedPropertyById($scope.ageLevelList, $scope.AgeGroupId, 'Value');
                                            AgeGroupName = "(" + AgeGroupName + ")";
                                        };
                                        $scope.programTemplateName = item.PBTemplateName + AgeGroupName
                                        $scope.programTemplateId = item.PBTemplateId;
                                        //cProgramTemplateId = '';
                                    }, function () {
                                    });
                            }
                        }
                        else {
                            if (item.PBTemplateName === "None") {
                                item.PBTemplateName = '';
                            }
                            else {
                                AgeGroupName = global.getMatchedPropertyById($scope.ageLevelList, $scope.AgeGroupId, 'Value');
                                AgeGroupName = "(" + AgeGroupName + ")";
                            };
                            $scope.programTemplateName = item.PBTemplateName + AgeGroupName
                            $scope.programTemplateId = item.PBTemplateId;
                        }
                        global.slideModalShow('#templateSetting', '.page-header', 'L', configs);
                    };
                    $scope.cloneEvent = function (evt, addInSeries) {
                        isCopyEventClick = true;
                        isAddInIndividualSeries = !!addInSeries;
                        scheduler.cloneEvent(evt, $scope);
                    };
                    $scope._getStartDate = function (val) {
                        $scope.endDate = moment(val.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
                        endDateWithOneHourAdd = moment(val.toString()).add(1, 'hours').format('MM/DD/YYYY h:mm A');
                        if (!isCopyEventClick) {
                            $("#enddate").val($scope.endDate);
                            $("#enddate").trigger('change');
                        }
                        if (isCopyEventClick) {
                            var endDate = moment(val.toString()).format('MM/DD/YYYY');
                            var time = moment(cEndDate.toString()).format('h:mm A');
                            var combinedDate = endDate + ' ' + time;
                            endDate = moment(combinedDate.toString()).format('MM/DD/YYYY h:mm A');
                            $("#enddate").val(endDate);
                            $("#enddate").trigger('change');
                        }
                    };
                    $scope._getEndDate = function (valEndDate, valStartDate, recurrenceRoles) {
                        var totalDays = valEndDate - valStartDate;
                        var date = moment(valEndDate.toString()).format('MM/DD/YYYY');
                        // $("#signUpDueDate").val(date);
                        //$("#signUpDueDate").change();
                        $(".k-recur-until").val(date);
                        $(".k-recur-until").change();
                    };

                    //Message to attendee list
                    $scope.msgAttendeeList = { SignUpList: [], InterestedList: [], WaitingList: [] };
                    $scope.openCoachMessageSlider = function () {

                        var msgInviteeList = [];

                        for (var i = 0; i < $scope.msgAttendeeList.SignUpList.length; i++) {
                            msgInviteeList.push({ Id: $scope.msgAttendeeList.SignUpList[i].UserId + ":I", Name: $scope.msgAttendeeList.SignUpList[i].Name });
                        }

                        for (var i = 0; i < $scope.msgAttendeeList.InterestedList.length; i++) {
                            msgInviteeList.push({ Id: $scope.msgAttendeeList.InterestedList[i].UserId + ":I", Name: $scope.msgAttendeeList.InterestedList[i].Name });
                        }

                        for (var i = 0; i < $scope.msgAttendeeList.WaitingList.length; i++) {
                            msgInviteeList.push({ Id: $scope.msgAttendeeList.WaitingList[i].UserId + ":I", Name: $scope.msgAttendeeList.WaitingList[i].Name });
                        }

                        var tempUsertype = "", otherInvitees = [];

                        if ($("#include-all-invitees").prop("checked") === true) {
                            for (var i = 0; i < $scope.invitessListPush.length; i++) {
                                tempUsertype = $scope.invitessListPush[i].ID.split(":")[1];

                                if (tempUsertype === 'Player' || tempUsertype === 'Coach') {
                                    if (global.getMatchedIndexByObject(msgInviteeList, "Id", $scope.invitessListPush[i].UserId + ":I") < 0) {
                                        msgInviteeList.push({ Id: $scope.invitessListPush[i].UserId + ":I", Name: $scope.invitessListPush[i].Name });
                                    }
                                }
                                else {
                                    msgInviteeList.push({
                                        Id: $scope.invitessListPush[i].ID.substring(0, $scope.invitessListPush[i].ID.indexOf(":") + 2),
                                        Name: $scope.invitessListPush[i].Name
                                    });
                                }
                            }
                        }

                        if (msgInviteeList.length) {
                            $scope.$broadcast("OpenMessageSliderForCoach", msgInviteeList);
                        }
                        else {
                            alert("Please select atleast one invitee.");
                        }
                    }

                    $scope.onAttendeeSelect = function (userId, name, type) {
                        if (type === 'signup') {
                            if ($("#msg-attendee-" + userId).prop("checked") === true) {
                                $scope.msgAttendeeList.SignUpList.push({ UserId: userId, Name: name });
                            }
                            else {
                                var idx = global.getMatchedIndexByObject($scope.SignUpRequiredList.ATTENDEES, "UserId", userId);
                                if (idx > -1) {
                                    $scope.msgAttendeeList.SignUpList.splice(idx, 1);
                                }
                            }
                        }
                        else if (type === 'interested') {
                            if ($("#msg-attendee-" + userId).prop("checked") === true) {
                                $scope.msgAttendeeList.InterestedList.push({ UserId: userId, Name: name });
                            }
                            else {
                                var idx = global.getMatchedIndexByObject($scope.inviteeListByStatus, "UserId", userId);
                                if (idx > -1) {
                                    $scope.msgAttendeeList.InterestedList.splice(idx, 1);
                                }
                            }
                        }
                        else if (type === 'waiting') {
                            if ($("#msg-attendee-" + userId).prop("checked") === true) {
                                $scope.msgAttendeeList.WaitingList.push({ UserId: userId, Name: name });
                            }
                            else {
                                var idx = global.getMatchedIndexByObject($scope.inviteeListByStatus, "UserId", userId);
                                if (idx > -1) {
                                    $scope.msgAttendeeList.WaitingList.splice(idx, 1);
                                }
                            }
                        }
                    }

                    $scope.onAttendeeSelectAll = function (attendeeList, type) {

                        if (type === 'signup') {
                            $scope.msgAttendeeList.SignUpList = [];
                            if ($("#select-all-attendees").prop("checked") === true) {
                                for (var i = 0; i < attendeeList.length; i++) {
                                    $scope.msgAttendeeList.SignUpList.push({ UserId: attendeeList[i].UserId, Name: attendeeList[i].Value });
                                    attendeeList[i].IsSelected = true;
                                    $("#msg-attendee-" + attendeeList[i].UserId).prop("checked", true);
                                }
                            }
                            else {
                                for (var i = 0; i < attendeeList.length; i++) {
                                    attendeeList[i].IsSelected = false;
                                    $("#msg-attendee-" + attendeeList[i].UserId).prop("checked", false);
                                    $("#msg-attendee-" + attendeeList[i].UserId).removeAttr("checked");
                                }
                            }
                        }
                        else if (type === 'interested') {
                            $scope.msgAttendeeList.InterestedList = [];
                            var tempInterestedList = global.getMatchedListByProperty(attendeeList, "AcceptType", "I");
                            if ($("#select-all-interested").prop("checked") === true) {
                                for (var i = 0; i < tempInterestedList.length; i++) {
                                    $scope.msgAttendeeList.InterestedList.push({ UserId: tempInterestedList[i].UserId, Name: tempInterestedList[i].FullName });
                                    attendeeList[i].IsSelected = true;
                                    $("#msg-attendee-" + tempInterestedList[i].UserId).prop("checked", true);
                                }
                            }
                            else {
                                for (var i = 0; i < tempInterestedList.length; i++) {
                                    attendeeList[i].IsSelected = false;
                                    $("#msg-attendee-" + tempInterestedList[i].UserId).prop("checked", false);
                                    $("#msg-attendee-" + tempInterestedList[i].UserId).removeAttr("checked");
                                }
                            }
                        }
                        else if (type === 'waiting') {
                            $scope.msgAttendeeList.WaitingList = [];
                            var tempWaitingList = global.getMatchedListByProperty(attendeeList, "AcceptType", "W");
                            if ($("#select-all-waiting").prop("checked") === true) {
                                for (var i = 0; i < tempWaitingList.length; i++) {
                                    $scope.msgAttendeeList.WaitingList.push({ UserId: tempWaitingList[i].UserId, Name: tempWaitingList[i].FullName });
                                    attendeeList[i].IsSelected = true;
                                    $("#msg-attendee-" + tempWaitingList[i].UserId).prop("checked", true);
                                }
                            }
                            else {
                                for (var i = 0; i < tempWaitingList.length; i++) {
                                    attendeeList[i].IsSelected = false;
                                    $("#msg-attendee-" + tempWaitingList[i].UserId).prop("checked", false);
                                    $("#msg-attendee-" + tempWaitingList[i].UserId).removeAttr("checked");
                                }
                            }
                        }
                    }

                    //Coach message for invitees
                    $scope.msg = {
                        IsAllAttendeeSelected: false,
                        IsAllInterestedSelected: false,
                        IsAllWaitingSelected: false,
                        IsAllInviteeIncluded: false
                    };

                    $scope.showAttendeeForMessage = function () {

                        $scope.msgAttendeeList = { SignUpList: [], InterestedList: [], WaitingList: [] };
                        $("#select-all-attendees").prop("checked", false);
                        $("#select-all-interested").prop("checked", false);
                        $("#select-all-waiting").prop("checked", false);
                        $("#include-all-invitees").prop("checked", false);

                        $scope.msg.IsAllAttendeeSelected = false;
                        $scope.msg.IsAllInterestedSelected = false;
                        $scope.msg.IsAllWaitingSelected = false;
                        $scope.msg.IsAllInviteeIncluded = false;

                        scheduler.getWhoAreSigningList($scope, "eventAttendeeMessageSlider");
                        scheduler.getInviteeListByStatus($scope);

                        //get the maxm z-index of the respective div or elm
                        var index = parseInt(global.findHighestZIndex('.popupSlide'));
                        $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
                        $('.modal-content.second-popup').css({ 'z-index': index + 3 });

                    };

                    $scope.eventAttendeeMessageSliderCloseBtn = function () {
                        global.slideModalShow('#eventAttendeeMessageSlider', '.page-header');
                    }

                    $scope.eventAttendeeMessageSliderCompExp = function () {
                        global.slideModalMinMax('#eventAttendeeMessageSlider', '.page-header');
                    }

                    //readOnlySlider
                    $scope.coachReadOnlyTemplateSliderCloseBtn = function () {
                        $scope.isGrpEvtAllSelected = false;
                        global.slideModalShow('#coachReadOnlyTemplateSlider', '.page-header', 'M');
                    };

                    $scope.coachReadOnlyTemplateSliderCompExp = function () {
                        global.slideModalMinMax('#coachReadOnlyTemplateSlider', '.page-header', 'M');
                    };

                    //team aprrove status check
                    $scope.showTeamApproveWarning = false;
                    $scope.checkTeamApprovalStatus = function (seasonTeamId) {

                        $scope.ChangeInTeam = true;
                        $scope.ChangedTeamId = seasonTeamId;
                        if ($scope.ChangeInTeam) {
                            try {
                                $("#opponentTeamID").data("kendoDropDownList").dataSource.read();
                            }
                            catch (e) {
                                console.log(e);
                            }
                        }
                        if (!seasonTeamId || seasonTeamId === '0') {
                            $scope.showTeamApproveWarning = false;
                            return;
                        }
                        var rosterStatus = global.getMatchedPropertyByProperty($scope.TeamDataSource1, "SeasonTeamId", seasonTeamId, "RosterStatus")
                        if (rosterStatus == 'A') {
                            $scope.showTeamApproveWarning = false;
                        }
                        else {
                            $scope.showTeamApproveWarning = true;
                        }
                    };


                    $scope.changeTeam = function (seasonTeamId) {
                        $scope.ChangeInTeam = true;
                        $scope.ChangedTeamId = seasonTeamId;
                        if ($scope.ChangeInTeam) {
                            try {
                                $("#opponentTeamID").data("kendoDropDownList").dataSource.read();
                            }
                            catch (e) {
                                console.log(e);
                            }
                        }
                    };

                    //$scope.checkOpponentOther = function () {
                    //	$scope.otherTeamOption = true;
                    //};

                    $scope.createIndividualEventTrue = function (dataItem, rules) {

                        if (rules) {
                            dataItem.isCopyEvent = true;
                        } else {
                            dataItem.isCopyEvent = false;
                        }
                    };

                    $scope.showWhoAreSigning = function (config) {

                        var printThis = config && config.print === true ? true : false;

                        if (printThis) {
                            var printFn = function () {
                                setTimeout(function () {
                                    window.print();
                                }, 999);
                            };
                            scheduler.getWhoAreSigningList($scope, null, printFn);
                        }
                        else {
                            scheduler.getWhoAreSigningList($scope);
                        }

                        scheduler.getInviteeListByStatus($scope);

                        //get the maxm z-index of the respective div or elm
                        var index = parseInt(global.findHighestZIndex('.popupSlide'));
                        $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
                        $('.modal-content.second-popup').css({ 'z-index': index + 3 });
                    };

                    $scope.showWhoAreAttending = function (isAllInvities, filterWaitingList, filterInterestedList) {
                        $timeout(function () {
                            $scope.checkedAll.isChecked = false;
                            $("#checkedAllId").prop('checked', false);
                        }, 500);

                        scheduler.getWhoAreAttendingNew($scope, isAllInvities, filterWaitingList, filterInterestedList);

                        //get the maxm z-index of the respective div or elm
                        var index = parseInt(global.findHighestZIndex('.popupSlide'));
                        $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
                        $('.modal-content.second-popup').css({ 'z-index': index + 3 });
                    };

                },
                getLookupsForPlayer: function ($scope) {
                    var getProgramType = function () {
                        API.get("/Scheduler/GetProgramTypeLookUp").then(function (data) {
                            $scope.programTypeList = data;
                            defaultProgramTypeCode = $scope.programTypeList[0].ProgramTypeCode;
                        }, function (data) {

                        });
                    }; getProgramType();

                    var getEventTypePreLoad = function () {
                        var model = {
                            SportsId: _sportsID,
                            OrganizationId: _orgId
                        };
                        API.getWithParams("/EventType/GetEventTypesV2", model).then(function (data) {
                            $scope.eventTypeListPreLoaded = data['Data'];
                            $scope.isEventServiceOrProductType = false;
                        });
                    }; getEventTypePreLoad();


                    $scope.PlayerReadOnlyTemplateSliderCloseBtn = function () {
                        $scope.isGrpEvtAllSelected = false;
                        global.slideModalShow('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
                    };

                    $scope.PlayerReadOnlyTemplateSliderCompExp = function () {
                        global.slideModalMinMax('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
                    };

                },
                customAgendaMonthlyView: function () {
                    var customMyAgenda = kendo.ui.AgendaView.extend({
                        nextDate: function () {
                            var startDate = this.startDate();
                            return new Date(startDate.setMonth(startDate.getMonth() + 1));
                        },
                        previousDate: function () {
                            //var endDate = this.endDate();
                            var startDate = this.startDate();
                            return new Date(startDate.setMonth(startDate.getMonth() - 1));
                            //return new Date(endDate.setMonth(endDate.getMonth() - 1));
                        },
                        endDate: function () {
                            return kendo.date.addDays(kendo.ui.AgendaView.fn.endDate.call(this), 23);
                        }
                    });
                    return customMyAgenda;
                },
                customCoachDayView: function () {
                    var customDayView = kendo.ui.DayView.extend({
                        name: "coach"
                    });
                    return customDayView;
                },
                eventImageForCoach: function ($scope) {
                    if (!_isCoach) {
                        return;
                    }

                    $scope.openEventImageSlider = function () {
                        $scope._isEventImgaeRemove = true;
                        $scope.selectedEventImg = '';
                        $scope.croppedEventImg.EventImg = ' ';
                        global.slideModalShow('#uploadEventImageSlider', '.page-header', 'S');
                        $("#eventImageUploadField").replaceWith($("#eventImageUploadField").val('').clone(true));
                    };

                    $scope.uploadEventImageSliderCompExp = function () {
                        global.slideModalMinMax('#uploadEventImageSlider', '.page-header', 'S');
                    };

                    $scope.uploadEventImageSliderCloseBtn = function () {
                        global.slideModalShow('#uploadEventImageSlider', '.page-header', 'S');
                    };

                    $scope.croppedEventImg = { EventImg: '' };
                    $scope.selectedEventImg = '';
                    $scope.uploadEventImage = function () {
                        if ($scope.croppedEventImg.EventImg != '') {

                            $scope.eventImage = $scope.croppedEventImg.EventImg;
                            global.slideModalShow('#uploadEventImageSlider', '.page-header');
                            $('#uploadEventImageSlider.popupSlide').attr('size', '');
                            $scope.$emit('eventEmitedName', null);
                        }
                    }
                    $('input[type=file]#eventImageUploadField').on('change', function (evt) {
                        var file = evt.currentTarget.files[0];
                        if (window.FileReader) {
                            var reader = new FileReader();
                            reader.onload = function (evt) {
                                $scope.$apply(function ($scope) {
                                    $scope.selectedEventImg = evt.target.result;
                                });
                            };
                            reader.readAsDataURL(file);
                        }
                        else {
                            //For safari and lower browsers
                            FileReaderJS.convertToBase64String($upload, file, $scope, 'selectedImgCoach');
                        }
                    });
                    $scope.$on('eventEmitedName', function (event, data) {
                        angular.element(document.querySelector("#SelectedNameOnEvent")).val("");
                        $('SelectedNameOnEvent').val(null);
                    });

                    $scope._isEventImgaeRemove = false;

                    $scope.removeEventImage = function () {
                        $scope.croppedEventImg = { EventImg: '' };
                        $scope.selectedEventImg = '';
                        $scope.eventImage = "";
                        $scope._isEventImgaeRemove = true;
                    }

                    /*Event Doc upload*/
                    $scope.evtDocUpload = [];
                    $scope.evtDocFiles;
                    $scope.evtDocRemove = false;
                    $scope.onEvtDocSelect = function ($files) {
                        $scope.evtDocFiles = $files;
                    }
                    $scope.abortEvtDocUpload = function (index) {
                        $scope.evtDocUpload[index].abort();
                    }
                    $scope.removeEventDoc = function () {
                        $scope.evtDocRemove = true;
                        $scope.evtDocUpload = [];
                        $scope.evtDocFiles = [];
                    }
                },
                /* common functions, variables for both coach and player */
                commonServices: function ($scope) {
                    $scope.webBaseURL = window.baseURL;

                    $scope.viewEventDoc = function (docURL) {
                        window.open(docURL, "_blank");
                    },

                        //TransactionFee
                        $scope.initFeeSummary = function () {
                            $scope._feeSummary = {
                                CreditCardFee: 0.00,
                                TransactionFee: 0.00,
                                AttendeesTotalFee: 0.00,
                                OrgReceives: 0.00
                            };
                        };
                    $scope.initFeeSummary();

                    $scope._calculateFeeSummary = function (eventFee, creditCardFeesByInvitee, transactionFeesByInvitee) {

                        $scope.initFeeSummary();

                        if (!_orgId || _orgId === '0') {
                            return;
                        }

                        eventFee = parseFloat(eventFee);
                        $scope._feeSummary.AttendeesTotalFee = eventFee;
                        $scope._feeSummary.OrgReceives = eventFee;

                        if (orgTransactionFeeSetting.length) {

                            var a = orgTransactionFeeSetting.filter(function (p) { return eventFee > p.UptoCost });
                            var len = a.length;
                            if (orgTransactionFeeSetting.length === a.length) len = len - 1;

                            $scope._feeSummary.TransactionFee = parseFloat(orgTransactionFeeSetting[len].TransactionFee);
                        }
                        else {
                            $scope._feeSummary.TransactionFee = 0.00;
                        }

                        var tempTransactionFee = $scope._feeSummary.TransactionFee;
                        if (transactionFeesByInvitee !== true) {
                            tempTransactionFee = 0.00;
                        }

                        $scope._feeSummary.CreditCardFee = ((eventFee + tempTransactionFee) * 3.5 / 100) + 0.30;
                        $scope._feeSummary.CreditCardFee = $filter('number')($scope._feeSummary.CreditCardFee, 2);


                        if (creditCardFeesByInvitee === true) {
                            $scope._feeSummary.AttendeesTotalFee = $scope._feeSummary.AttendeesTotalFee + Math.round($scope._feeSummary.CreditCardFee * 100) / 100;
                        }
                        else {
                            $scope._feeSummary.OrgReceives = $scope._feeSummary.OrgReceives - Math.round($scope._feeSummary.CreditCardFee * 100) / 100;
                        }

                        if (transactionFeesByInvitee === true) {
                            $scope._feeSummary.AttendeesTotalFee = $scope._feeSummary.AttendeesTotalFee + Math.round($scope._feeSummary.TransactionFee * 100) / 100;

                        }
                        else {
                            $scope._feeSummary.OrgReceives = $scope._feeSummary.OrgReceives - Math.round($scope._feeSummary.TransactionFee * 100) / 100;
                        }

                    };

                    $scope.hitterAndHandicapEvent = function (eventId, eventTitle, startDate, FeeAmount, IsSingUpRequred) {
                        if (_isCoach) {
                            $scope.$broadcast('openHitterHandicapPage', { EventMetaId: eventId, Title: eventTitle, TryoutData: startDate, FeeAmount: FeeAmount, IsSingUpRequred: IsSingUpRequred });
                        }
                        if (_isPlayer) {
                            $scope.$broadcast('openHitterHandicapPagePlayer', { EventMetaId: eventId, Title: eventTitle, TryoutData: startDate, FeeAmount: FeeAmount, IsSingUpRequred: IsSingUpRequred });
                        }
                    };

                    /** Group Events **/
                    $scope.initGroupFeeSummary = function () {
                        $scope._groupFeeSummary = {
                            CreditCardFee: 0.00,
                            TransactionFee: 0.00,
                            AttendeesTotalFee: 0.00,
                            OrgReceives: 0.00
                        };
                    };
                    $scope.initGroupFeeSummary();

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

                        var tempTrFee = $scope._groupFeeSummary.TransactionFee;
                        if (transactionFeesByInvitee !== true) {
                            tempTrFee = 0.00;
                        }

                        $scope._groupFeeSummary.CreditCardFee = parseFloat((eventFee + tempTrFee) * 3.5 / 100) + 0.30;

                        var tempCrFee = $scope._groupFeeSummary.CreditCardFee;
                        if (creditCardFeesByInvitee !== true) {
                            tempCrFee = 0.00;
                        }

                        $scope._groupFeeSummary.ProcessingFee = Math.round((tempCrFee + tempTrFee) * 100) / 100;
                        if (creditCardFeesByInvitee === true) {
                            $scope._groupFeeSummary.AttendeesTotalFee = $scope._groupFeeSummary.AttendeesTotalFee + Math.round(tempCrFee * 100) / 100;
                        }

                        if (transactionFeesByInvitee === true) {
                            $scope._groupFeeSummary.AttendeesTotalFee = $scope._groupFeeSummary.AttendeesTotalFee + Math.round($scope._groupFeeSummary.TransactionFee * 100) / 100;
                        }

                    }

                    $scope._selectedGroupEvents = [];
                    $scope.groupEventFee = 0.00;
                    var tempGrpIndex = -1;

                    $scope.onGroupEventSelect = function (evt) {
                        if (evt.PaymentStatusLookupName !== 'partiallyrefunded' && evt.PaymentStatusLookupName !== 'refunded') {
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
                    }

                    $scope.onGroupEventSelectAll = function (evtList) {

                        if (evtList.PaymentStatusLookupName !== 'partiallyrefunded' && evtList.PaymentStatusLookupName !== 'refunded') {
                            if ($("#select-all-grp-events").prop("checked") === true) {
                                $scope.isGrpEvtAllSelected = true;
                                $scope._selectedGroupEvents = [];
                                $scope.groupEventFee = 0.00;
                                for (i = 0; i < evtList.length; i++) {
                                    if ($scope._eventDetail.SingleFeeForGroupEvent) {
                                        if (evtList[i].EventAcceptedFlag !== true && evtList[i].AcceptType !== 'W' && (evtList[i].SignupCount < evtList[i].MaxMemberAllowed)) {
                                            evtList[i].IsGrpEvtSelected = true;
                                            if (evtList[i].PaymentStatusLookupName == null) {
                                                $scope._selectedGroupEvents.push(evtList[i]);
                                                $("#grp-event-" + evtList[i].EventMetaId).prop("checked", true);

                                                $scope.groupEventFee += evtList[i].EventFee;
                                                $scope._calculateGroupFeeSummary($scope.groupEventFee, $scope._eventDetail.CreditCardFeesByInvitee, $scope._eventDetail.TransactionFeesByInvitee);
                                            }
                                        }
                                    } else {
                                        if (evtList[i].EventAcceptedFlag !== true && evtList[i].PaidForEvent !== true && evtList[i].AcceptType !== 'W' && (evtList[i].SignupCount < evtList[i].MaxMemberAllowed)) {
                                            evtList[i].IsGrpEvtSelected = true;
                                            if (evtList[i].PaymentStatusLookupName !== 'refunded' && evtList[i].PaymentStatusLookupName !== 'partiallyrefunded') {
                                                $scope._selectedGroupEvents.push(evtList[i]);
                                                $("#grp-event-" + evtList[i].EventMetaId).prop("checked", true);
                                                $scope.groupEventFee += evtList[i].EventFee;
                                            }
                                            $scope._calculateGroupFeeSummary($scope.groupEventFee, $scope._eventDetail.CreditCardFeesByInvitee, $scope._eventDetail.TransactionFeesByInvitee);
                                        }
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
                    }

                    $scope.onGroupEventSelectNoFeeAll = function (evtList) {
                        for (i = 0; i < evtList.length; i++) {
                            if (evtList[i].EventAcceptedFlag !== true && (evtList[i].SignupCount < evtList[i].MaxMemberAllowed)) {
                                if ($("#select-all-grp-events").prop("checked") === true) {
                                    $scope.isGrpEvtAllSelected = true;
                                    $scope._selectedGroupEvents = [];
                                    $scope._selectedGroupEvents.push(evtList[i]);
                                }
                                else {
                                    $scope.isGrpEvtAllSelected = false;
                                    for (i = 0; i < evtList.length; i++) {
                                        evtList[i].IsGrpEvtSelected = false;
                                        $("#grp-event-" + evtList[i].EventMetaId).prop("checked", false);
                                    }
                                    $scope._selectedGroupEvents = [];
                                }
                            }
                        }
                    }


                    $scope._skipSurvey = function (surveyId, eventMetaId, eventTitle) {

                        dialogService.showDialog('Confirmation', 'Are you sure you want to skip survey?').then(function () {
                            var model = {};
                            model.SkipFlag = true;
                            model.EventMetaId = eventMetaId;
                            var skipedRecall = blockUI.instances.get('skipedRecall');
                            skipedRecall.start();
                            API.post('/Survey/UserSurveySkipUpdate', model, { ShowLoader: true }).then(function (data) {
                                scheduler.refreshEventDetail(eventMetaId, $scope);
                                $timeout(function () {
                                    skipedRecall.stop();
                                }, 2000);
                            }, function (res) {
                                $timeout(function () {
                                    skipedRecall.stop();
                                }, 500);
                            });
                        }, function () {
                            //no
                        });

                    };

                    $scope._undoSkipSurvey = function (surveyId, eventMetaId, eventTitle) {
                        var model = {};
                        model.SkipFlag = false;
                        model.EventMetaId = eventMetaId;
                        var skipedRecall = blockUI.instances.get('skipedRecall');
                        skipedRecall.start();
                        API.post('/Survey/UserSurveySkipUpdate', model, { ShowLoader: true, }).then(function (data) {
                            scheduler.refreshEventDetail(eventMetaId, $scope);
                            $timeout(function () {
                                skipedRecall.stop();
                            }, 2000);
                        }, function (res) {
                            $timeout(function () {
                                skipedRecall.stop();
                            }, 500);
                        });
                    };

                    //$scope.isReservationEnabled = false;
                    $scope.onChangeEventLocation = function (locationId) {

                        if (locationId > 0) {
                            var location = global.getMatchedPropertyByProperty($scope._eventLocationLookup, "LocationId", locationId, null);
                            if (location && location.HasStation) {
                                $scope.isReservationEnabled = true;
                                $scope._selectedReservation = null;
                            }
                            else {
                                $scope._selectedReservation = null;
                                $scope.isReservationEnabled = false;
                            }
                        }
                        else {
                            $scope.isReservationEnabled = false;
                        }
                    };

                    $scope.getStationReadView = function (stationId) {
                        API.get("/Station/GetStationDetail?stationId=" + stationId).then(function (data) {
                            $scope._stationReadOnly = data.Data;
                            global.slideModalShow('#orgStationReadOnlySlider', '.page-header', 'S');
                        });
                    };
                    $scope.orgStationReadOnlySliderCompExp = function () {
                        global.slideModalMinMax('#orgStationReadOnlySlider', '.page-header', 'S');
                    };
                    $scope.orgStationReadOnlySliderCloseBtn = function () {
                        global.slideModalShow('#orgStationReadOnlySlider', '.page-header', 'S');
                    };

                    //set repeat until date to endate
                    $scope._adjustEventRecUntilDate = function (endDate, rule) {
                        if (rule) {
                            var fields = rule.split(";");
                            var keyValue = "";
                            for (var i = 0; i < fields.length; i++) {
                                if (fields[i].indexOf("UNTIL") > -1) {
                                    keyValue = fields[i].split("=");
                                    break;
                                }
                            }
                            //if UNTIL date is set
                            if (keyValue && moment.utc(keyValue[1], "YYYYMMDDThhmmssZ") < moment.utc(endDate)) {
                                $(".k-recur-until .k-input").val(moment.utc(endDate).format('M/DD/YYYY'));
                                $(".k-recur-until .k-input").change();
                            }
                        }
                    };

                    //print attendees
                    $scope._printAttendees = function (eventMetaId) {
                        window.open(baseURL + "/admin-c#/eventattendeesprint?eid=" + eventMetaId, "_blank");
                    }

                    $scope._excelExportAttendees = function () {

                        function fnExcelReport(tables) {

                            var html = "";
                            for (var i = 0; i < tables.length; i++) {
                                var tbl = tables[i];
                                tbl.skipColumns = tbl.skipColumns || [];

                                var tab = document.getElementById(tbl.id); // id of table
                                var copyTab = tab;
                                var lines = copyTab.rows.length;

                                if (lines > 1) {
                                    var header = '<table class="table table-striped" border="1px" style="font-size:15px"><tr bgcolor="#DFDFDF">' +
                                        '<td>' + tbl.header + '</td>' +
                                        '</tr></table>';
                                    var tab_text = header + '<table class="table table-striped" border="1px" style="font-size:15px">';
                                    // the first headline of the table
                                    if (lines > 0) {
                                        //tab_text = tab_text + '<tr bgcolor="#DFDFDF">' + tab.rows[0].innerHTML + '</tr>';
                                    }

                                    // table data lines, loop starting from 1
                                    for (var j = 0; j < lines; j++) {
                                        tab_text += "<tr";
                                        if (j === 0) {
                                            tab_text += ' bgcolor="#DFDFDF"';
                                        }
                                        tab_text += ">";
                                        for (var k = 0; k < tab.rows[j].cells.length; k++) {
                                            if (tbl.skipColumns.indexOf(k) < 0) {
                                                tab_text += "<td>" + tab.rows[j].cells[k].innerHTML + "</td>";
                                            }
                                        }
                                        tab_text += "</tr>";
                                    }
                                    tab_text = tab_text + "</table>";
                                    tab_text = tab_text.replace(/<a[^>]*>|<\/a>/g, "");             //remove if u want links in your table
                                    tab_text = tab_text.replace(/<img[^>]*>/gi, "");                 // remove if u want images in your table
                                    tab_text = tab_text.replace(/<input[^>]*>|<\/input>/gi, "");    // reomves input params

                                    html += tab_text;
                                }

                            }

                            var ua = window.navigator.userAgent;
                            var msie = ua.indexOf("MSIE ");

                            // if Internet Explorer
                            if (msie > 0 || !!navigator.userAgent.match(/Trident.*rv\:11\./)) {
                                txtArea1.document.open("txt/html", "replace");
                                txtArea1.document.write(tab_text);
                                txtArea1.document.close();
                                txtArea1.focus();
                                sa = txtArea1.document.execCommand("SaveAs", true, "EventAttendeesExport.xls");
                            }
                            else // other browser not tested on IE 11{
                                sa = window.open('data:application/vnd.ms-excel,' + encodeURIComponent(html));
                            return (sa);
                        }

                        var tables = [
                            { id: "attendees-export", header: "Attendees List", skipColumns: [8] }, // skipColumns => index of column to skip export
                            { id: "waiting-export", header: "Waiting List", skipColumns: [] },
                            { id: "interested-export", header: "Interested List", skipColumns: [] }
                        ];

                        fnExcelReport(tables);

                    };


                    //RecurrenceDatesSlider

                    $scope.viewEventRecurrenceDates = function (startDate, endDate, recurrenceRule) { // starDate ,endDate,recurrenceRule are data from event calender

                        $scope.RecurrenceEventDate = [];
                        $scope.mainEventStartDate = startDate;
                        $scope.mainEventEndDate = endDate;

                        var params = {
                            startDate: startDate,
                            endDate: endDate,
                            rule: recurrenceRule
                        };
                        API.getWithParams("/Scheduler/GetEventRecurringDates", params, { ShowLoader: true }).then(function (data) {
                            $scope.RecurrenceEventDate = data.Data;
                            global.slideModalShow('#RecurrenceDatesSlider', '.page-header', 'S');
                        });

                    };

                    $scope.removeRecurrenceDate = function (index) {
                        if (confirm("Do you want to delete?")) {
                            $scope.RecurrenceEventDate.splice(index, 1);
                        }
                    };

                    var initEventRecDateAdd = function () {
                        $scope._recDate = {
                            StartDate: $scope.mainEventStartDate,
                            EndDate: $scope.mainEventEndDate
                        };
                    };

                    $scope.addEventRecurrenceDateList = function () {
                        initEventRecDateAdd();
                        global.slideModalShow('#addEventRecurrenceDateSlider', '.page-header', 'XS');
                    };

                    $scope.pushEventRecNewDate = function () {
                        var startDateMomentObj = moment.utc($scope._recDate.StartDate, 'M/D/YYYY h:mm A');
                        var endDateMomentObj = moment.utc($scope._recDate.EndDate, 'M/D/YYYY h:mm A');

                        if (global.getMatchedPropertyByProperty($scope.RecurrenceEventDate, "StartDate", startDateMomentObj.format('YYYY-MM-DDTHH:mm:ss') + ".000Z")) {
                            alertService.showDialog("Event Validation", "Event Date Already Exist.");
                            return;
                        }

                        if (startDateMomentObj >= endDateMomentObj) {
                            alertService.showDialog("End Date Must Be Greater Than Start Date", "End Date Must Be Greater Than Start Date.");
                            return;
                        }

                        $scope.RecurrenceEventDate.push({
                            StartDate: startDateMomentObj.format('YYYY-MM-DDTHH:mm:ss') + ".000Z",
                            EndDate: endDateMomentObj.format('YYYY-MM-DDTHH:mm:ss') + ".000Z"
                        });
                        global.slideModalShow('#addEventRecurrenceDateSlider', '.page-header', 'XS');
                    };

                    $scope.sendReminder = function (eventMetaId) {
                        schedulerdialogReminderService
                            .showDialog('Reminder', 'Send To.')
                            .then(function (radioValue) {

                                var sendTo = '';
                                if (radioValue === 'allinvitees') {
                                    sendTo = 'A';
                                }
                                if (radioValue === 'signuped') {
                                    sendTo = 'S';
                                }

                                var model = {
                                    eventMetaId: eventMetaId,
                                    sendTo: sendTo
                                };
                                API.post('/Scheduler/SendEventReminder', model, { ShowLoader: true, }).then(function (data) {

                                }, function (res) {
                                });


                            }, function (eventMetaId) {
                            });
                    };
                }

            };
            return scheduler;


        }]);

    app.factory('schedulerdialogServiceDDL', ['$q', 'API', function ($q, API) {

        var ddlHtml = "";
        function getSeacionData() {

            var _orgId = 0;
            _orgId = localStorage._OrgId;

            if (_orgId && _orgId > 0 && _orgId != '0') {
                API.getWithParams('/organization/getcurrentfutureorgseason/' + _orgId, { ShowLoader: true }).then(function (data) {
                    var mainData = [];
                    mainData = data.Data;
                    for (var i = 0; i < mainData.length; i++) {
                        ddlHtml += "<option value=" + mainData[i].SeasonId + ">" + mainData[i].SeasonName + "</option>";
                    }
                });
            }
        }; getSeacionData();

        function showDialog(title, message) {
            // getSeacionData();
            var deferred = $q.defer();

            var html = "";
            if (message != "") {

                html =
                    '<div id="myDialogWindow" style="visibility:visible"> ' +
                    ' <div style="text-align: center; width:100%"> ' +
                    '<div class="row">' + '<div class="col-sm-6 col-sm-offset-3">' + '<label class="pull-left">What Season do you want to copy this event to?</label>' + '<select class="form-control" id="seasionSelectedId">' + ddlHtml + '</select>  </div>' +
                    '<div class="col-sm-6 col-sm-offset-3 margin-top-20"><p class="text-right">' + message + '</p><button class="k-button k-primary" id="yesButton">Yes</button> ' +
                    '   <button class="k-button" id="noButton"">No</button> ' + '</div>'
                    +
                    '</div> ';
            } else {
                html =
                    '<div id="myDialogWindow" style="visibility:visible"> ' +
                    ' <div style="text-align: center; width:100%"> ' +
                    '<div class="row">' + '<div class="col-sm-6 col-sm-offset-3">' + '<label class="pull-left">What Season do you want to copy this event to?</label>' + '<select class="form-control" id="seasionSelectedId">' + ddlHtml + '</select>  </div>' +
                    '<div class="col-sm-6 col-sm-offset-3 margin-top-20"> <button class="k-button k-primary" id="yesButton">OK</button> ' +
                    '</div>' +
                    '</div> ';
            }

            $('body').append(html);
            var orgSeasonId = 0;
            orgSeasonId = localStorage._OrgSeasonId;
            if (orgSeasonId && orgSeasonId > 0 && orgSeasonId != '0') {
                $('#seasionSelectedId').val(orgSeasonId);
            }
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                actions: []
            });
            var dialog = windowDiv.data("kendoWindow");
            $('#yesButton').click(function (e) {
                // var customNotificationMessage = ($('#customNotificationMessage').val());

                var selectedSeasionId = ($('#seasionSelectedId').val());
                //alert(selectedSeasionId);
                //return;
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.resolve(selectedSeasionId);
            });
            $('#noButton').click(function (e) {
                dialog.close();
                var selectedSeasionId = ($('#seasionSelectedId').val());
                $('#myDialogWindow').remove();
                deferred.reject(selectedSeasionId);
            });
            dialog.center();
            dialog.open();
            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;
            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });
            }, 100);
            return deferred.promise;

        }
        return { showDialog: showDialog };
    }]);

})(angular.module('CommonModule'));