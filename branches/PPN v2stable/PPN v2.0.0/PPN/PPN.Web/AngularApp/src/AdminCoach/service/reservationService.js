/**** reservation scheduler services ***/
(function (app) {
    app.factory('ReservationUtility', [function () {
        var utility = {
            dayMapper: {
                Sunday: 1,
                Monday: 2,
                Tuesday: 3,
                Wednesday: 4,
                Thursday: 5,
                Friday: 6,
                Saturday: 7
            },
            convertTimeToDecimalFormat: function (ot) {
                // input format 08:30 AM => 8.5
                return moment.utc(ot, 'hh:mm A').format("H") * 1 + moment.utc(ot, 'hh:mm A').format("m") / 60;
            },
            getDatetimeDifferenceInDecimalFormat: function (dt1, dt2) {
                // input format => 2017-06-30T10:30:00.000Z - 2017-06-30T08:00:00.000Z = 2.5
                return parseInt(moment.utc(moment.utc(dt1).diff(moment.utc(dt2))).format("h")) + (parseInt(moment.utc(moment.utc(dt1).diff(moment.utc(dt2))).format("mm")) / 60);
            },
            colorRestrictedCells: function (ot, ct, st, et, offset) {
                // ot,ct => location open hours.. st,et => filter time range
                $("#rv_scheduler .k-nonwork-hour").removeClass("k-nonwork-hour");
                var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                var viewName = rv_scheduler.viewName();
                var totalRows = $("#rv_scheduler .k-scheduler-content table.k-scheduler-table>tbody >tr").length;
                var columnCount = 7;

                //scheduler view start and dates
                var view_sd = new Date(moment(rv_scheduler.view()._startDate).format("MM/DD/YYYY hh:mm A"));
                var view_ed = new Date(moment(rv_scheduler.view()._endDate).add("days", 1).format("MM/DD/YYYY hh:mm A"));
                var tempToday = offset ? moment().utcOffset(offset) : moment();
                var today = new Date(tempToday.format("MM/DD/YYYY hh:mm A"));
                var skipPastRestriction = false;
                
                //check if past view
                if (today < view_sd) {
                    skipPastRestriction = true;
                }

                if (viewName === "day") {
                    columnCount = $("#rv_scheduler .k-scheduler-header .k-scheduler-table>tbody>tr").first().find("th").length;
                    
                    //skip if not current day view
                    if (moment(rv_scheduler.view()._startDate).format("MM/DD/YYYY") !== tempToday.format("MM/DD/YYYY")) {
                        skipPastRestriction = true;
                    }
                }

                //all past
                if (today > view_ed) {
                    for (var j = 1; j <= columnCount; j++) {
                        for (var i = 1; i <= totalRows ; i++) {
                            $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                        }
                    }
                }
                else {
                    // currentDay = 1 incase of starting day is today, Sunday = 1
                    var currentDay = this.dayMapper[tempToday.format("dddd")],
                        currentHr = (tempToday.hour() * 2) + (tempToday.minute() >= 30 ? 2 : 1);
                    if ($("#rv_scheduler .k-scheduler-fullday > a").text() === 'Show full day') {
                        currentHr = currentHr > st * 2 ? currentHr - st * 2 : 0;
                    }

                    var otDiff = (ot - st) * 2;
                    var ctDiff = (ct - et) * (-2);
                    var stationRowCount = (et - st) * 2;
                    var stationCount = totalRows / stationRowCount;
                    var sfactor = 0, eFactor = 0;
                    
                    if (viewName === "day") {
                        eFactor = stationRowCount;

                        //upper band restriction
                        if (otDiff > 0) {
                            for (var i = 1; i <= otDiff; i++) {
                                for (var j = 1; j <= columnCount; j++) {
                                    $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                }
                            }
                        }
                        //lower band restriction
                        if (ctDiff > 0) {
                            for (var i = eFactor; i > (eFactor - ctDiff); i--) {
                                for (var j = 1; j <= columnCount; j++) {
                                    $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                }
                            }
                        }

                        //current datetime restriction
                        if (!skipPastRestriction) {
                            for (var j = 1; j <= columnCount; j++) {
                                for (var i = 1; i <= eFactor; i++) {
                                    if (i <= currentHr) {
                                        $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                    }
                                }
                            }
                        }
                    }
                    else {
                        for (var k = 0; k < stationCount; k++) {
                            sfactor = k * stationRowCount;//0,24,48
                            eFactor = (k + 1) * stationRowCount;

                            if (otDiff > 0) {
                                for (var i = sfactor + 1; i <= (sfactor + otDiff); i++) {
                                    for (var j = 1; j <= columnCount; j++) {
                                        $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                    }
                                }
                            }
                            if (ctDiff > 0) {
                                for (var i = eFactor; i > (eFactor - ctDiff); i--) {
                                    for (var j = 1; j <= columnCount; j++) {
                                        $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                    }
                                }
                            }

                            if (!skipPastRestriction) {
                                for (var j = 1; j <= currentDay; j++) {
                                    for (var i = sfactor + 1; i <= eFactor; i++) {
                                        if (j < currentDay) {
                                            $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                        }
                                        // currentHr + 2 => 1hr added to current hr
                                        else if (i - sfactor <= currentHr) {
                                            $('#rv_scheduler .k-scheduler-content table.k-scheduler-table >tbody >tr:nth-child(' + i + ')>td:nth-child(' + j + ')').removeClass("k-today").addClass("restricted-hour");
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
            },
            getTotalOpenHoursByDatetime: function (startDate, endDate, openingHour, closingHour) {
                var timeDiff = this.convertTimeToDecimalFormat(closingHour) - this.convertTimeToDecimalFormat(openingHour);
                var totalDays = parseInt(moment(endDate, 'MM/DD/YYYY').format('DD')) - parseInt(moment(startDate, 'MM/DD/YYYY').format('DD'));
                
                return timeDiff * totalDays;
            },
            setRecurrenceRuleUntilDatetime: function (recRule) {
                if (recRule && (recRule.indexOf("UNTIL") > -1)) {
                    var dt = recRule.substr(recRule.indexOf('UNTIL') + 6, 16);
                    var fd = dt.substring(0, 4) + "-" + dt.substring(4, 6) + "-" + dt.substring(6, 8) + dt.substring(8, 11) + ':' +
                        dt.substring(11, 13) + ':' + dt.substring(13, 16);
                    var databb = moment(fd).format('MM-DD-YYYY').split('-'); // add/sub local time
                    var dateStr = databb[2] + databb[0] + databb[1] + 'T235959Z';
                    if (recRule.toString().lastIndexOf('UNTIL=') > -1) {
                        recRule = spliceString(recRule.toString(), recRule.toString().lastIndexOf('UNTIL='), 22, 'UNTIL=' + dateStr);
                    }
                }
                return recRule;
            },
            getSchedulerViewEndDate: function (viewName, sd) {
                if (viewName === 'day') {
                    return sd.add("days", 1).format('MM/DD/YYYY');
                }
                else {
                    return sd.add("days", 7).format('MM/DD/YYYY');
                }
            }
        };
        return utility;
    }]);
    app.factory('ReservationService',
        ['API', 'dialogService', 'blockUI', '$timeout', 'inform', 'alertService', 'localStorageService', 'ReservationUtility', 'customDialogService', '$filter',
    function (API, dialogService, blockUI, $timeout, inform, alertService, localStorageService, ReservationUtility, customDialogService, $filter) {
        var userToken = localStorageService.getUserToken();
        var _orgId = localStorageService.getOrgId();
        var _myUserId = localStorageService.userId;
        var todayDatetime = moment().format("MM/DD/YYYY");
        var spliceString = function (string, index, numToDelete, char) {
            return string.substr(0, index) + char + string.substr(index + numToDelete);
        }
        var isMobNTab = window.global.isTabOrMobile;
        var commonBlock = blockUI.instances.get('commonBlockUI');
        var orgTransactionFeeSetting = [];
        var getPPNTransactionFeeSetting = function (orgId) {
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
                        } catch (e) {
                            console.log(e);
                        }
                    }
                });
            }
        }
        getPPNTransactionFeeSetting();
        var reservationSchema = {};
        var setReservationSchema = function () {
            reservationSchema = {
                model: {
                    id: "reservationId",
                    fields: {
                        reservationId: {
                            from: "ReservationId",
                            type: "number",
                            defaultValue: 0,
                            nullable: true
                        },
                        title: {
                            from: "Title",
                            defaultValue: "",
                            validation: {
                                required: true
                            }
                        },
                        reservationTypeId: {
                            from: "ReservationTypeId",
                            nullable: true,
                            defaultValue: null
                        },
                        start: {
                            type: "date",
                            from: "StartDate"
                        },
                        end: {
                            type: "date",
                            from: "EndDate"
                        },
                        startDate: {
                            type: "date",
                            from: "StartDate",
                            defaultValue: moment().format('MM/DD/YYYY 8:00 AM')
                        },
                        endDate: {
                            type: "date",
                            from: "EndDate",
                            defaultValue: moment().format('MM/DD/YYYY 9:00 AM')
                        },
                        timezone: {
                            from: "TimeZone",
                            defaultValue: ""
                        },
                        description: {
                            from: "Description",
                            defaultValue: ""
                        },
                        amount: {
                            from: "Amount",
                            defaultValue: 0.0
                        },
                        stationId: {
                            type: "number",
                            from: "StationId",
                            nullable: true,
                            defaultValue: null
                        },
                        recurrenceId: {
                            from: "RecurrenceId",
                            nullable: true,
                            defaultValue: null
                        },
                        recurrenceRule: {
                            from: "RecurrenceRule",
                            defaultValue: ""
                        },
                        recurrenceException: {
                            from: "RecurrenceException",
                            defaultValue: ""
                        },
                        organizationId: {
                            from: "OrganizationId",
                            defaultValue: _orgId
                        },
                        colorCode: {
                            from: "ColorCode",
                            defaultValue: "#606FC7"
                        },
                        status: {
                            from: "Status"
                        },
                        allowEdit: {
                            from: "AllowEdit",
                            type: "boolean",
                            nullable: true,
                            default: null
                        },
                        location: {
                            from: "Location"
                        },
                        organizationName: {
                            from: "OrganizationName"
                        },
                        reservedById: {
                            from: "ReservedById",
                            default: _myUserId
                        },
                        reservedByName: {
                            from: "ReservedByName"
                        },
                        isEntireLocation: {
                            from: "IsEntireLocation",
                            type: "boolean",
                            nullable: true,
                            default: false
                        },
                        isWholeDay: {
                            from: "IsWholeDay",
                            type: "boolean",
                            nullable: true,
                            default: false
                        },
                        isBulkPayment: {
                            from: "IsBulkPayment",
                            type: "boolean",
                            nullable: true,
                            default: false
                        }
                    }
                },
                parse: function (response) {
                    return response["Data"];
                }
            }
        }
        setReservationSchema();

        // use this to map reservation detail (edit/readonly view)
        var mapReservationDetail = function (fromModel, toModel) {
            toModel.stationId = fromModel.StationId;
            toModel.stationName = fromModel.StationName;
            toModel.reservationId = fromModel.ReservationId;
            toModel.reservationTypeId = fromModel.ReservationTypeId;
            toModel.timezone = fromModel.TimeZone;
            toModel.amount = fromModel.Amount;
            toModel.description = fromModel.Description;
            toModel.startDate = moment.utc(fromModel.StartDate).format('MM/DD/YYYY hh:mm a');
            toModel.endDate = moment.utc(fromModel.EndDate).format('MM/DD/YYYY hh:mm a');
            toModel.rvDate = moment.utc(fromModel.StartDate).format('MM/DD/YYYY');
            toModel.rvStartTime = moment.utc(fromModel.StartDate).format('hh:mm a');
            toModel.rvEndTime = moment.utc(fromModel.EndDate).format('hh:mm a');
            toModel.organizationId = fromModel.OrganizationId;
            toModel.totalAmount = fromModel.TotalAmount;
            toModel.isPaid = fromModel.IsPaid;
            toModel.organizationName = fromModel.OrganizationName;
            toModel.reservedByName = fromModel.ReservedByName;
            toModel.reservationGroupJson = fromModel.ReservationGroupJson;
            toModel.requestId = fromModel.RequestId;
            toModel.recurrenceId = null;
            toModel.recurrenceRule = "";
            toModel.recurrenceException = null;
            toModel.locationId = fromModel.LocationId;
            toModel.isBulkPayment = fromModel.IsBulkPayment;
            toModel.isEntireLocation = fromModel.IsEntireLocation;
            toModel.isWholeDay = fromModel.IsWholeDay;
            toModel.reservationHour = fromModel.ReservationHour;
        }

        // clear scheduler popup (hack)
        var reservationSchedulerDialogClose = function () {
            if ($('#reservationEventSlider').filter(':hidden') && global.openedSliderQue.length != 0) {
                $('#reservationEventSliderBody >div.row').html('');
                global.slideModalShow('#reservationEventSlider', '.page-header', 'F');
            }
        };

        // Extended WeekView
        var customWeekView = kendo.ui.WeekView.extend({
            _createColumnsLayout: function (resources, inner) {
                return createCustomLayoutConfiguration("columns", resources, inner);
            },
            _createRowsLayout: function (resources, inner) {
                return createCustomLayoutConfiguration("rows", resources, inner);
            }
        });
        function createCustomLayoutConfiguration(name, resources, inner) {
            var resource = resources[0];
            if (resource) {
                var configuration = [];
                var data = resource.dataSource.view();
                var defaultObj = {};
                for (var i = 0; i < data.length; i++) {
                    defaultObj = {
                        Id: kendo.htmlEncode(kendo.getter(resource.dataValueField)(data[i])),
                        Name: kendo.htmlEncode(kendo.getter(resource.dataTextField)(data[i])),
                        FeePerHour: kendo.htmlEncode(kendo.getter(resource.feePerThirtyMinutes)(data[i])) * 2,
                        OpeningHour: kendo.htmlEncode(kendo.getter(resource.openingHour)(data[i])),
                        ClosingHour: kendo.htmlEncode(kendo.getter(resource.closingHour)(data[i])),
                        ThumbnailPath: kendo.htmlEncode(kendo.getter(resource.thumbnailPath)(data[i]))
                    }
                    template = kendo.template($("#stationGroupHeaderTemplate").html());
                    var obj = {
                        text: template(defaultObj),
                        className: "k-slot-cell"
                    };
                    obj[name] = createCustomLayoutConfiguration(name, resources.slice(1), inner);
                    configuration.push(obj);
                }
                return configuration;
            }
            return inner;
        }
        var scheduler = {
            getSchedulerOptions: function ($scope, conditions) {
                var schedulerOptions = {
                    date: todayDatetime,
                    currentTimeMarker: false,
                    //selectable: true,
                    views: [
                    {
                        type: "day",
                        title: "day",
                        group: {
                            resources: ["Stations"]
                        }
                    },
                    {
                        type: customWeekView,
                        title: "week",
                        group: {
                            resources: ["Stations"],
                            date: true,
                            orientation: "vertical"
                        },
                        selected: true
                    }],
                    //groupHeaderTemplate: kendo.template($("#groupHeaderTemplate").html()),
                    height: "500px",
                    allDaySlot: false,
                    animation: true,
                    timezone: "Etc/UTC",
                    showWorkHours: true,
                    workDayStart: new Date(moment().format("YYYY/MM/DD ") + $scope._filter.StartTime),
                    workDayEnd: new Date(moment().format("YYYY/MM/DD ") + $scope._filter.EndTime),
                    mobile: true,
                    color: true,
                    messages: {
                        save: "UPDATE",
                        //cancel: "Close",
                        destroy: "Cancel Reservation",
                        deleteWindowTitle: "Cancel Reservation",
                        editable: {
                            confirmation: "Are you sure you want to cancel this reservation?"
                        }
                    },
                    editable: {
                        destroy: false,
                        update: true,
                        confirmation: true,
                        template: kendo.template($("#reservationEditTemplate").html())
                    },
                    dataSource: {
                        batch: false,
                        transport: {
                            autoSync: true,
                            read: {
                                url: apiURL + "/Reservation/GetReservationCalendarList",
                                beforeSend: function (xhr) {
                                    xhr.setRequestHeader('Authorization', 'bearer ' + userToken);
                                },
                                complete: function (data) {
                                    //console.log(data.responseText);
                                    $scope.$apply();

                                    //color
                                    var location = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", $scope._filter.LocationId, null);
                                    
                                    if (location) {
                                        var ot = ReservationUtility.convertTimeToDecimalFormat(location.OpeningHour);
                                        var ct = ReservationUtility.convertTimeToDecimalFormat(location.ClosingHour);
                                        var st = ReservationUtility.convertTimeToDecimalFormat($scope._filter.StartTime);
                                        var et = ReservationUtility.convertTimeToDecimalFormat($scope._filter.EndTime);
                                        if ($("#rv_scheduler .k-scheduler-fullday > a")[0].innerText === "SHOW BUSINESS HOURS") {
                                            st = 0;
                                            et = 24;
                                        }
                                        setTimeout(function () {
                                            // color cells
                                            ReservationUtility.colorRestrictedCells(ot, ct, st, et, $scope._filter.Offset);
                                        }, 500);
                                    }
                                }
                            },
                            // used only in case of update by dragging
                            update: {
                                url: function (data) {

                                    //console.log(data);
                                    data.RecurrenceRule = ReservationUtility.setRecurrenceRuleUntilDatetime(data.RecurrenceRule);
                                    
                                    //data.ReservationDateList = [];
                                    //data.ReservationDateList.push({
                                    //    StationId: data.StationId,
                                    //    StartDate: data.StartDate,
                                    //    EndDate: data.EndDate
                                    //});

                                    var isBulkUpdate = false;
                                    if ((data.IsBulkPayment && $("#isBulkUpdateReservation").prop("checked")) || data.IsEntireLocation) {
                                        isBulkUpdate = true;
                                    }

                                    var saveObj = {};
                                    saveObj.ReservationId = data.ReservationId;
                                    saveObj.Title = data.Title;
                                    saveObj.ReservationTypeId = null;
                                    saveObj.StartDate = data.StartDate;
                                    saveObj.EndDate = data.EndDate;
                                    saveObj.Description = null;
                                    saveObj.StationId = data.StationId;
                                    saveObj.IsBulkUpdate = isBulkUpdate;
                                                                        
                                    API.post("/Reservation/ModifyReservation", saveObj).then(function (res) {
                                        //refresh
                                        try {
                                            $scope.rv_scheduler.dataSource.read();
                                        } catch (e) { }
                                    }, function () {
                                        try {
                                            $scope.rv_scheduler.dataSource.read();
                                        } catch (e) { }
                                    });
                                }
                            },
                            // not in use
                            create: {
                                url: function (data) {
                                    data.ReservationDateList = [];
                                    if (data.RecurrenceRule) {
                                        data.RecurrenceRule = ReservationUtility.setRecurrenceRuleUntilDatetime(data.RecurrenceRule);
                                        data.ReservedBy = _myUserId;

                                        for (var i = 0; i < $scope._recurringDateList.length; i++) {
                                            data.ReservationDateList.push({
                                                StationId: $scope._recurringDateList[i].StationId,
                                                StartDate: $scope._recurringDateList[i].StartDate,
                                                EndDate: $scope._recurringDateList[i].EndDate
                                            });
                                        }
                                    }
                                    else {
                                        data.ReservationDateList.push({
                                            StationId: data.StationId,
                                            StartDate: data.StartDate,
                                            EndDate: data.EndDate
                                        });
                                    }
                                    
                                    ///Reservation/ReservationBookOnly
                                    API.post('/Reservation/ReservationUpdate', data).then(function (result) {
                                        //refresh
                                        $('#reservationEventSliderBody >div.row').html('');
                                        global.slideModalShow('#reservationEventSlider', '.page-header', 'F');
                                        var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                                        $scope.rv_scheduler.view(rv_scheduler.viewName());
                                    }, function (res) {
                                        try {
                                            $scope.rv_scheduler.view(rv_scheduler.viewName());
                                        } catch (e) {

                                        }
                                    });
                                },
                                complete: function (data) {
                                }
                            },
                            destroy: {
                                url: function (data) {
                                    API.delete("/Reservation/ReservationCancel/" + data.ReservationId).then(function (result) {
                                        try {
                                            $scope.rv_scheduler.dataSource.read();
                                        } catch (e) { }
                                    });
                                }
                            },
                            parameterMap: function (options, operation) {
                                var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");

                                if (!rv_scheduler) {
                                    location.reload();
                                    return false;
                                }

                                var sd = moment(rv_scheduler.view().startDate().toString());
                                //var ed = moment(rv_scheduler.view().endDate().toString());
                                if (operation === 'read') {

                                    var stationIds = null;
                                    if ($scope._filter.Stations && $scope._filter.Stations.length) {
                                        stationIds = [];
                                        for (var i = 0; i < $scope._filter.Stations.length; i++) {
                                            stationIds.push($scope._filter.Stations[i].StationId);
                                        }
                                        stationIds = stationIds.toString();
                                    }
                                    
                                    return {
                                        StartDate: sd.format('MM/DD/YYYY'),
                                        EndDate: ReservationUtility.getSchedulerViewEndDate(rv_scheduler.viewName(), sd),
                                        OrganizationId: _orgId,
                                        LocationId: $scope._filter.LocationId,
                                        UserTimeZoneOffset:  $scope._filter.TimeZone, //Location timezone
                                        ReservationStatus: $scope._filter.ReservationStatus,
                                        StationIds: stationIds,
                                        StationTypeId: $scope._filter.StationTypeId || null
                                    }
                                }
                            },
                        },
                        serverFiltering: true,
                        schema: reservationSchema
                    },
                    resources: [
                        {
                            field: "stationId",
                            title: "Station",
                            name: "Stations",
                            dataSource: {
                                transport: {
                                    read: function (e) {
                                        // _isLocationChanged = false if filter is applied
                                        if ($scope._isLocationChanged) {
                                            var params = {
                                                OrganizationId: _orgId,
                                                ShowAll: true,
                                                IsActive: true,
                                                LocationId: $scope._filter.LocationId
                                            }
                                            API.getWithParams("/Station/GetStationList", params).then(function (data) {
                                                $scope.allStations = data.Data["Stations"];

                                                var filteredStations = data.Data["Stations"];
                                                //$scope._filter.Stations = [];

                                                if ($scope._filter.StationTypeId) {
                                                    filteredStations = global.getMatchedListByProperty(filteredStations, 'StationTypeId', $scope._filter.StationTypeId);
                                                }
                                                
                                                filteredStations = filteredStations || [];

                                                var selectedStations = [];
                                                if ($scope._filter.Stations && $scope._filter.Stations.length) {
                                                    for (var i = 0; i < filteredStations.length; i++) {
                                                        if (global.getMatchedPropertyByProperty($scope._filter.Stations, "StationId", filteredStations[i].StationId)) {
                                                            filteredStations[i].IsChecked = true;
                                                            selectedStations.push(filteredStations[i]);
                                                        }
                                                    }
                                                }
                                                else {
                                                    for (var i = 0; i < filteredStations.length; i++) {
                                                        filteredStations[i].IsChecked = true;
                                                        selectedStations.push(filteredStations[i]);
                                                    }
                                                }
                                                
                                                //used for multi-select data source
                                                $scope._stationResource = filteredStations;
                                                //try { $scope.$apply(); } catch (e) { }

                                                //used for grouping resource
                                                e.success(selectedStations || []);
                                            });
                                        }
                                        else if ($scope._isStationTypeChanged) {
                                            var filteredStations = $scope.allStations;
                                            if ($scope._filter.StationTypeId) {
                                                filteredStations = global.getMatchedListByProperty(filteredStations, 'StationTypeId', $scope._filter.StationTypeId);
                                            }
                                            filteredStations = filteredStations || [];
                                            for (var i = 0; i < filteredStations.length; i++) {
                                                filteredStations[i].IsChecked = true;
                                            }
                                            $scope._stationResource = filteredStations;
                                            //try { $scope.$apply(); } catch (e) { }
                                            
                                            e.success(filteredStations || []);
                                        }
                                        else
                                        {
                                            var filteredStations = $scope._stationResource;
                                            filteredStations = filteredStations || [];
                                            filteredStations = global.getMatchedListByProperty(filteredStations, 'IsChecked', true);
                                            e.success(filteredStations || []);
                                        }
                                    }
                                }
                            },
                            dataValueField: "StationId",
                            dataTextField: "StationName",
                            feePerThirtyMinutes: "FeePerThirtyMinutes",
                            openingHour: "OpeningHour",
                            closingHour: "ClosingHour",
                            thumbnailPath: "Thumbnail"
                        }
                    ],
                    add: function (e) {
                       
                        var location = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", $scope._filter.LocationId, null);
                        var ot = location.OpeningHour;
                        var ct = location.ClosingHour;
                        ot = moment.utc(ot, 'hh:mm A').format("H") * 1 + moment.utc(ot, 'hh:mm A').format("m") / 60;
                        ct = moment.utc(ct, 'hh:mm A').format("H") * 1 + moment.utc(ct, 'hh:mm A').format("m") / 60;
                        var est = moment(e.event.start.toString()).format("H") * 1 + moment(e.event.start.toString()).format("m") / 60;
                        var eet = moment(e.event.end.toString()).format("H") * 1 + moment(e.event.end.toString()).format("m") / 60;
                        
                        $scope.reservationEditModel = {};
                        $scope.initReservationFee();

                        // reset location reservation flag
                        scheduler.resetScopeFlags($scope);

                        //append location detail
                        e.event.locationId = location.LocationId;
                        e.event.location = location.LocationName;
                        e.event.FeePerThirtyMinutes = location.FeePerThirtyMinutes;
                        e.event.FeePerDay = location.FeePerDay;

                        //get location fee 
                        scheduler.getLocationById(location.LocationId, true).then(function (res) {
                            res = res.Data;
                            if (res) {
                                $scope._filter.FeePerThirtyMinutes = res.FeePerThirtyMinutes;
                                $scope._filter.FeePerDay = res.FeePerDay;
                            }
                        });
                        
                        // add(1, "hours") => dayligth for CST
                        if (new Date(moment().utcOffset(location.Offset).format("MM/DD/YYYY hh:mm A")) > new Date(moment(e.event.start.toString()).format("MM/DD/YYYY hh:mm A"))) {
                            alertService.showDialog("Invalid date or time", "You are trying to make a reservation on past date or time.")
                            .then(function () {
                                //$('.k-overlay + .k-widget.k-window').detach();
                                $('.k-overlay').detach();
                            });
                            e.preventDefault();
                            return;
                        }
                        else {
                            $scope._recurringDateList = [];
                            
                            if (e.event.stationId > 0) {
                                var selectedStation = global.getMatchedPropertyByProperty($scope._stationResource, "StationId", e.event.stationId, null);
                                e.event.timezone = selectedStation["StationTimeZone"];
                                e.event.stationName = selectedStation["StationName"];
                                e.event.openingHour = selectedStation["OpeningHour"];
                                e.event.closingHour = selectedStation["ClosingHour"];
                                e.event.stationThumbnail = selectedStation["Thumbnail"];
                            }
                            e.event.startDate = moment(e.event.start.toString()).format('MM/DD/YYYY hh:mm A');
                            e.event.endDate = moment(e.event.startDate.toString()).add(30, 'minutes').format('MM/DD/YYYY hh:mm A');
                            e.event.rvDate = moment(e.event.start.toString()).format('MM/DD/YYYY');
                            e.event.rvStartTime = moment(e.event.start.toString()).format('hh:mm A');
                            e.event.rvEndTime = moment(e.event.start.toString()).add(30, 'minutes').format('hh:mm A');
                            e.event.reservationTypeId = 1; //$scope.reservationTypeDataSource[0].Id;
                            
                            if (est < ot || eet > ct) {
                                                                
                                customDialogService.showDialog("Warning",
                                    "<p>Reservation date is outside of business hours (" + location.OpeningHour + " - " + location.ClosingHour + ").</p>",
                                    { YesLabel: "SEND A REQUEST", NoLabel: "CANCEL" })
                                .then(function () {
                                    //yes
                                    $('.k-overlay').detach();

                                    $scope.rv_request = {};
                                    $scope.rv_request = e.event;
                                    
                                    $scope.getRecurringDatesByRule({
                                        'StationId': e.event.stationId,
                                        'StationName': e.event.stationName,
                                        'StartDate': e.event.startDate,
                                        'EndDate': e.event.endDate,
                                        'RecurrenceRule': "",
                                        'IsRequest': true,
                                        'ReservationId': 0
                                    });
                                    
                                    global.slideModalShow('#reservationRequestSlider', '.page-header', 'M');
                                    
                                    //alertService.showDialog("Request Sent", "<p>Your request for reservation has been sent.</p>" +
                                    //    "<p>You will be notified as soon as your request is approved/declined.</p><p>Thank you.</p>");
                                });
                                
                                e.preventDefault();
                                return;
                            }
                            else {
                                $('.k-window.k-widget').css({ 'visibility': 'hidden' });
                                //check availability & calculate fee summary
                                $scope.getRecurringDatesByRule({
                                    'StationId': e.event.stationId,
                                    'StationName': e.event.stationName,
                                    'StartDate': e.event.startDate,
                                    'EndDate': e.event.endDate,
                                    'RecurrenceRule': "",
                                    'IsRequest': false,
                                    'ReservationId': 0
                                });

                                
                                    if (!isMobNTab) {
                                        $timeout(function () {
                                            var configs = {
                                                bgScroll: false
                                            }
                                            global.slideModalShow('#reservationEventSlider', '.page-header', 'F', configs);
                                            $('#reservationEventSec').parents('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#reservationEventSliderBody > div.row');
                                            $('.reservation-btn-sec >a.btn').appendTo($('#reservationEventSliderBody').find('.k-edit-buttons.k-state-default'));
                                            //$('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#TestSchedularSliderBody');
                                            $('.k-overlay + .k-widget.k-window').detach();
                                            $('.k-overlay').detach();
                                        },2000);
                                       
                                    }
                                    if (isMobNTab) {
                                        $timeout(function () {
                                            var winHeight = $(window).height();
                                            $('.km-pane-wrapper').css({ 'position': 'fixed', 'z-index': '10001', 'top': '0', 'left': '0', 'height': winHeight, 'padding-bottom': '50px', 'background-color': '#fff'});

                                            //$('#edit.k-popup-edit-form.k-scheduler-edit-form.k-mobile-list.km-widget.km-view.ng-scope').unbind('touchmove',function(e){
                                            //    $('.km-scroll-container').css({'position':'fixed','top':'0px','width':'100%','height':'100%','overflow-y':'scroll'});

                                            //});
                                        }, 2000);
                                    }
                                    setTimeout(function () {
                                        $(".k-edit-buttons").find(".k-scheduler-update").hide();
                                    }, 2000);
                                
                                
                            }
                        }
                    },
                    edit: function (e) {
                        $('.k-window.k-widget').css({ 'visibility': 'hidden' });
                        if (e.event.reservationId) {
                            
                            $scope._currenctUid = e.event.uid;
                            $scope._recurringDateList = [];
                            $scope.reservationEditModel = {};
                            // reset location reservation flag
                            scheduler.resetScopeFlags($scope);

                            var detailParams = {
                                ReservationId: e.event.reservationId
                                //UserTimezone: global.userTimezoneOffset
                            };
                            API.getWithParams('/Reservation/GetReservationDetail', detailParams, { ShowLoader: true })
                            .then(function (data) {
                                data = data.Data;

                                //Calculate reservation hour if paid
                                if (data.IsPaid) {
                                    data.ReservationHour = ReservationUtility.getDatetimeDifferenceInDecimalFormat(data.EndDate, data.StartDate);
                                }
                                else {
                                    data.ReservationHour = null;
                                }

                                //Reservation detail model
                                $scope.reservationEditModel = data;

                                //allow edit if not paid & has permissions
                                if (data.AllowEdit === true && !data.IsPaid) {
                                    mapReservationDetail(data, e.event); //fromObj, toObj (assign into  e.event for binding.)
                                    if (e.event.stationId > 0) {
                                        var selectedStation = global.getMatchedPropertyByProperty($scope._stationResource, "StationId", e.event.stationId, null);
                                        e.event.openingHour = selectedStation["OpeningHour"];
                                        e.event.closingHour = selectedStation["ClosingHour"];
                                        e.event.stationThumbnail = selectedStation["Thumbnail"];

                                        $scope.reservationEditModel.OpeningHour = selectedStation["OpeningHour"];
                                        $scope.reservationEditModel.ClosingHour = selectedStation["ClosingHour"];
                                        $scope.reservationEditModel.StationThumbnail = selectedStation["Thumbnail"];
                                    }

                                    //Map Reservation list
                                    for (var i = 0; i < data.ReservationGroupJson.length; i++) {
                                        $scope._recurringDateList.push({
                                            ReservationId: data.ReservationGroupJson[i].ReservationId,
                                            StationId: data.ReservationGroupJson[i].StationId,
                                            StationName: data.ReservationGroupJson[i].StationName,
                                            StartDate: data.ReservationGroupJson[i].StartDate,
                                            EndDate: data.ReservationGroupJson[i].EndDate,
                                            ReservationCharge: data.ReservationGroupJson[i].ReservationCharge,
                                            IsValid: true,
                                            IsPaid: data.ReservationGroupJson[i].IsPaid,
                                            Title: data.ReservationGroupJson[i].Title
                                        });
                                        $scope.reservationEditModel.ReservationGroupJson[i].IsValid = true;
                                    }

                                    // store fee summary
                                    $scope._revFeeSummary = {
                                        CreditCardFee: data.CreditCardFee,
                                        TransactionFee: data.TransactionFee,
                                        TotalAmount: data.TotalAmount,
                                        DiscountAmount: data.DiscountAmount,
                                        ReservationFee: data.ReservationCharge
                                    };

                                    //if (data.GroupId) {
                                    /*if (data.IsBulkPayment) {
                                        $scope._revFeeSummary = {
                                            CreditCardFee: data.CreditCardFee,
                                            TransactionFee: data.TransactionFee,
                                            TotalAmount: data.TotalAmount,
                                            DiscountAmount: data.DiscountAmount,
                                            ReservationFee: data.ReservationCharge
                                        };
                                    }
                                    else {
                                        $scope._processReservationTotalFee();
                                    }*/

                                    var location = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", $scope._filter.LocationId, null);

                                    //get location fee 
                                    scheduler.getLocationById(location.LocationId, true).then(function (res) {
                                        res = res.Data;
                                        if (res) {
                                            $scope._filter.FeePerThirtyMinutes = res.FeePerThirtyMinutes;
                                            $scope._filter.FeePerDay = res.FeePerDay;
                                        }
                                    });

                                    var buttonsContainer = e.container.find(".k-edit-buttons");
                                    var saveButton = buttonsContainer.find(".k-scheduler-update");
                                    var deleteButton = buttonsContainer.find(".k-scheduler-delete");
                                    setTimeout(function () {
                                        //hide update button for past date
                                        //if (new Date(moment().utcOffset(location.Offset).format("MM/DD/YYYY hh:mm A")) > new Date(moment(e.event.start.toString()).format("MM/DD/YYYY hh:mm A"))) {
                                            //saveButton.hide();
                                        //}
                                        //always hide scheduler save button, use custom button - continue reservation 
                                        saveButton.hide();
                                        if (data.IsPaid === true) {
                                            deleteButton.hide();
                                            //make end time readonly
                                            $("#rvEndTime").data("kendoTimePicker").readonly();
                                        }
                                        else {
                                            deleteButton.show();
                                        }
                                    }, 1000);
                                    if (!isMobNTab) {
                                        $timeout(function () {
                                            var configs = {
                                                bgScroll: false
                                            }
                                            global.slideModalShow('#reservationEventSlider', '.page-header', 'F', configs);
                                            $('#reservationEventSec').parents('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#reservationEventSliderBody > div.row');
                                            $('.reservation-btn-sec >a.btn').appendTo($('#reservationEventSliderBody').find('.k-edit-buttons.k-state-default'));
                                            //$('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').appendTo('#TestSchedularSliderBody');
                                            $('.k-overlay + .k-widget.k-window').detach();
                                            $('.k-overlay').detach();
                                        }, 1000);
                                    }
                                    if (isMobNTab) {
                                        $timeout(function () {
                                            var winHeight = $(window).height();
                                            $('.km-pane-wrapper').css({ 'position': 'fixed', 'z-index': '10001', 'top': '0', 'left': '0', 'height': winHeight, 'padding-bottom': '50px', 'background-color': '#fff' });
                                            //var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
                                            //var zIndexVal = $(prevOpenedSliderId).css('z-index');
                                            //zIndexVal = parseInt(zIndexVal) + 1;
                                            //$('.km-pane-wrapper').css({ 'z-index': zIndexVal });
                                        }, 1000);
                                    }
                                }
                                else {
                                    $('.k-overlay + .k-widget.k-window').detach();
                                    $('.k-overlay').detach();
                                    
                                    global.slideModalShow('#reservationReadOnlySlider', '.page-header', 'M');

                                    e.preventDefault();
                                    return;
                                }

                                //update is called only if e.event.dirty = true
                                e.event.dirty = true;
                            },
                            function (res) {
                                //$('.k-overlay + .k-widget.k-window').detach();
                                $('.k-overlay').detach();
                                e.preventDefault();
                            });
                        }
                    },
                    save: function (e) {
                        if (e.event.end && e.event.start) {
                            e.event.start = new Date(e.event.start);
                            e.event.end = new Date(e.event.end);
                        }
                        if (e.event.allowEdit == true && e.event.endDate == undefined && e.event.startDate == undefined) {
                            e.event.startDate = moment(e.event.start).format('MM/DD/YYYY hh:mm A');
                            e.event.endDate = moment(e.event.end).format('MM/DD/YYYY hh:mm A');
                        }
                        return e;
                    },
                    cancel: function (e) {
                        if ($scope.isTabNMob) {
                            setTimeout(function () {
                                 $('.km-pane-wrapper').css({ 'position': 'relative', 'z-index': 'initial', 'top': 'initial', 'left': 'initial', 'height': '900px', 'background-color': '#fff' });
                            }, 700);
                        }
                        if (!$scope.isTabNMob) {
                            $('#reservationEventSliderBody > div.row').html('');
                            global.slideModalShow('#reservationEventSlider', '.page-header', 'F');
                        }
                    },
                    remove: function (e) {
                    },
                    moveEnd: function (e) {
                        
                        if (!e.event.allowEdit) {
                            alertService.showDialog('Permission Denied', 'You don\'t have permission to reschedule this reservation.');
                            e.preventDefault();
                            return;
                        }
                        return e;
                    },
                    resize: function (e) {
                        e.preventDefault();
                    },
                    dataBound: function (evt) {
                        $("#rv_scheduler .k-scheduler-fullday > a").click(function (e) {
                            scheduler.schedulerViewNavigate($scope);
                        });

                        $("#rv_scheduler .k-scheduler-toolbar .k-nav-prev > a").click(function (e) {
                            scheduler.schedulerViewNavigate($scope);
                        });

                        $("#rv_scheduler .k-scheduler-toolbar .k-nav-today > a").click(function (e) {
                            scheduler.schedulerViewNavigate($scope);
                        });

                        $("#rv_scheduler .k-scheduler-toolbar .k-nav-next > a").click(function (e) {
                            scheduler.schedulerViewNavigate($scope);
                        });
                    }
                }
                return schedulerOptions;
            },
            refreshReservationDetail: function ($scope, reservationId) {
                if (reservationId) {
                    $scope._recurringDateList = [];
                    $scope.reservationEditModel = {};
                    var detailParams = {
                        ReservationId: reservationId,
                        UserTimezone: global.userTimezoneOffset
                    };
                    API.getWithParams('/Reservation/GetReservationDetail', detailParams, { ShowLoader: true })
                    .then(function (data) {
                        data = data.Data;
                        $scope.reservationEditModel = data;
                    });
                }
            },
            getTimeZoneLookUpList: function () {
                var timeZoneLookUpList = {
                    transport: {
                        read: function (e) {
                            API.get("/CommonLookup/GetGeneralLookupJSON/PPNTIMEZONE").then(function (data) {
                                e.success(data["PPNTIMEZONE"]);
                            }, function (data) {
                                e.error([]);
                            });
                        }
                    }
                }
                return timeZoneLookUpList;
            },
            getStationListByLocationId: function (locationId, callback) {
                var params = {
                    OrganizationId: _orgId,
                    ShowAll: true,
                    IsActive: true,
                    LocationId: locationId
                }
                API.getWithParams("/Station/GetStationList", params).then(function (data) {
                    callback(data.Data["Stations"]);
                });
            },
            getLocationById: function (locationId, replaceFee) {
                replaceFee = replaceFee || false;
                return API.get("/Location/GetLocationByLocationId/" + locationId + "/" + replaceFee);
            },
            checkReservationDateDetail: function ($scope, params) {
                
                if (!params.StartDate || !params.EndDate) {
                    alert("Please enter valid start and end date.");
                    return;
                }
                    
                var obj = {
                    StationId: params.StationId,
                    StartDate: params.StartDate,
                    EndDate: params.EndDate,
                    RecurrenceRule: params.RecurrenceRule || "",
                    IsRequest: params.IsRequest == true ? true : false,
                    ReservationId: params.ReservationId > 0 ? params.ReservationId: null 
                };
                return API.post("/Reservation/GetReservationFeeDetail", JSON.stringify(obj), { ShowSuccessMessage: false, LoaderText: "Loading..." });
            },
            schedulerViewNavigate: function ($scope) {
                // e.currentTarget.innerText = Show full day || Show business hours
                var location = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", $scope._filter.LocationId, null);
                // reset filters to location open hours
                if (location) {
                    $scope._filter.StartTime = location.OpeningHour;
                    $scope._filter.EndTime = location.ClosingHour;
                    try { $scope.$apply(); } catch (e) { }
                }
            },
            commonMethods: function ($scope) {
                if (isMobNTab) {
                    $scope.isTabNMob = true;
                    $scope.makeClassTrue = false;
                }
                else {
                    $scope.isTabNMob = false;
                    $scope.makeClassTrue = true;
                }
                // Close slider by id
                $scope.closeSlider = function (id) {
                    global.slideModalShow('#' + id, '.page-header');
                };
                $scope.minMaxSlider = function (id, size) {
                    global.slideModalMinMax('#' + id, '.page-header', size || 'L');
                };
                // get recurriong date list
                $scope._recurringDateList = [];
                $scope.getRecurringDatesByRule = function (params, callback) {
                    
                    // set as false to reset the check availability call
                    $scope.isRecRuleChanged = false;
                    $scope._recurringDateList = [];
                    if (!params.StartDate || !params.EndDate) {
                        alert("Please enter valid start and end date.");
                        return;
                    }
                    
                    var obj = {
                        StationId: params.StationId,
                        StartDate: params.StartDate,
                        EndDate: params.EndDate,
                        RecurrenceRule: params.RecurrenceRule || "",
                        IsRequest: params.IsRequest == true ? true : false,
                        ReservationId: params.ReservationId > 0 ? params.ReservationId: null 
                    };
                    API.post("/Reservation/GetReservationFeeDetail", JSON.stringify(obj), { ShowSuccessMessage: false, LoaderText: "Loading..." })
                        .then(function (data) {
                        var dateList = data.Data;
                        for (var i = 0; i < dateList.length; i++) {
                            dateList[i].StationId = params.StationId;
                            dateList[i].StationName = params.StationName;
                            dateList[i].ReservationId = params.ReservationId;
                        }
                        $scope._recurringDateList = dateList;
                        $scope._processReservationTotalFee();
                        if (!params.IsRequest) {
                            $timeout(function () {
                                //var reservationEventSliderBodyHeight = $('#reservationEventSliderBody').height();
                                $('#reservationEventSliderBody > div.row > .k-popup-edit-form').height($(window).height() + $('.recurring-date-list').height());
                            }, 1000);
                        }

                        if (callback) {
                            callback();
                        }
                        
                    });
                };
                //Edit reservation datetimeo on create
                $scope.checkAvailableReservation = function (params) {
                    
                    if (!params.StartDate || !params.EndDate) {
                        alert("Please enter valid start and end date.");
                        return;
                    }

                    var obj = {
                        StationId: params.StationId,
                        StartDate: params.StartDate,
                        EndDate: params.EndDate,
                        RecurrenceRule: "",
                        IsRequest: false,
                        ReservationId: null
                    };
                    return API.post("/Reservation/GetReservationFeeDetail", JSON.stringify(obj), { ShowSuccessMessage: false, LoaderText: "Checking..." });
                };


                $scope.isRecRuleChanged = false;
                // hide never
                $scope.onChangeRecurrenceRule = function (rule, rvDate) {
                    $(".k-recur-end-never").closest("li").hide();
                    //$(".k-recur-view .k-edit-field").last().children().first().children().first().hide();
                    if (rule && rule.indexOf("UNTIL") < 0 && rule.indexOf("COUNT") < 0) {
                        $(".k-recur-view .k-recur-end-until").trigger("click");
                        //change until date acc to end date
                        //$(".k-recur-until.k-input").data("kendoDatePicker").value(rvDate);
                        //var recurrenceEditor = $("#reservationEventSec").find("[data-role=recurrenceeditor]").data("kendoRecurrenceEditor");
                        //recurrenceEditor._until.setOptions({ min: rvDate });
                    }
                    $scope.isRecRuleChanged = true;
                };
                //TransactionFee
                $scope.initReservationFee = function () {
                    $scope._revFeeSummary = {
                        CreditCardFee: 0.00,
                        TransactionFee: 0.00,
                        TotalAmount: 0.00,
                        DiscountAmount: 0.00,
                        ReservationFee: 0.00,
                        FeePerThirtyMinutes: 0.00,
                        FeePerday: 0.00
                    };
                };
                $scope.initReservationFee();
                $scope._calculateReservationFee = function (reservationFee) {
                    $scope.initReservationFee();
                    reservationFee = parseFloat(reservationFee);
                    $scope._revFeeSummary.ReservationFee = reservationFee;
                    var inputReservationFee = reservationFee;

                    //Discount case
                    try {
                        if ($scope.reservationEditModel.DiscountAmount > 0) {
                            //var seriesCount = $scope.reservationEditModel.ReservationGroupJson.length || 1;
                            reservationFee = reservationFee - $scope.reservationEditModel.DiscountAmount; // * seriesCount;
                            $scope._revFeeSummary.DiscountAmount = $scope.reservationEditModel.DiscountAmount; // * seriesCount;
                        }
                    } catch (e) {

                    }
                    
                    if (reservationFee > 0) {
                        if (orgTransactionFeeSetting.length) {
                            var a = orgTransactionFeeSetting.filter(function (p) { return inputReservationFee > p.UptoCost });
                            var len = a.length;
                            if (orgTransactionFeeSetting.length === a.length) len = len - 1;
                            $scope._revFeeSummary.TransactionFee = parseFloat(orgTransactionFeeSetting[len].TransactionFee);
                        }
                        else {
                            $scope._revFeeSummary.TransactionFee = 0.00;
                        }
                        $scope._revFeeSummary.TransactionFee = reservationFee > 0 ? $scope._revFeeSummary.TransactionFee : 0.00;
                        //round to 2 decimal place
                        $scope._revFeeSummary.TransactionFee = Math.round($scope._revFeeSummary.TransactionFee * 100) / 100;
                        
                        var tempTransactionFee = $scope._revFeeSummary.TransactionFee;
                        var tempCreditCardFee = parseFloat((reservationFee + tempTransactionFee) * 0.035);
                        // calculate credit card fee
                        $scope._revFeeSummary.CreditCardFee = tempCreditCardFee > 0 ? tempCreditCardFee + 0.30 : 0.00;

                        //round to 2 decimal place
                        $scope._revFeeSummary.CreditCardFee = Math.round($scope._revFeeSummary.CreditCardFee * 100) / 100;

                        //amt + tr + cr fee
                        $scope._revFeeSummary.TotalAmount = reservationFee + $scope._revFeeSummary.TransactionFee + $scope._revFeeSummary.CreditCardFee;
                        
                        $scope._revFeeSummary.TotalAmount = Math.round($scope._revFeeSummary.TotalAmount * 100) / 100;
                    }
                    else {
                        $scope._revFeeSummary.TransactionFee = 0.00;
                        $scope._revFeeSummary.CreditCardFee = 0.00;
                        $scope._revFeeSummary.TotalAmount = 0.00;
                    }
                };
                $scope.onChangeStationMultiselect = function () {
                }
                $scope.reservationTypeDataSource = [];
                $scope.reservationType_kOptions = {
                    dataSource: {
                        transport: {
                            read: function (e) {
                                API.get('/Reservation/GetReservationTypeSelectList').then(function (data) {
                                    $scope.reservationTypeDataSource = data.Data;
                                    e.success(data.Data);
                                });
                            }
                        }
                    }
                };
                $scope.changeRvEndtimeByStartime = function (sdt, hours) {
                    try {
                        // change endTime by hal hour by default
                        hours = hours || 0.5;
                        return moment.utc(sdt).add(hours, "hours").format("hh:mm A");
                    } catch (e) {
                        return "";
                    }
                };
                $scope._dateToday = moment().format("MM/DD/YYYY");
                //remove reservation for new reservation case
                $scope._removeStationDate = function (idx, startDate, endDate) {
                    var dateString = moment.utc(startDate).format("ddd MMM DD, YYYY") + " @" +
                        moment.utc(startDate).format("hh:mm A") + " - " +
                        moment.utc(endDate).format("hh:mm A");
                    dialogService.showDialog("Remove Reservation", "Do you want to remove the reservation on " + dateString + " ?").then(function () {
                        $scope._recurringDateList.splice(idx, 1);
                        $scope._processReservationTotalFee();
                    });
                }
                //cancel reservation for edit reservation case
                $scope._cancelReservation = function (reservationId, startDate, endDate, reservationList, idx) {
                    var dateString = moment.utc(startDate).format("ddd MMM DD, YYYY") + " @" +
                        moment.utc(startDate).format("hh:mm A") + " - " +
                        moment.utc(endDate).format("hh:mm A");
                    dialogService.showDialog("Cancel Reservation", "Do you want to cancel the reservation on " + dateString + " ?").then(function () {
                        API.delete("/Reservation/ReservationCancel/" + reservationId).then(function (data) {
                            //refresh reservation
                            reservationList.splice(idx, 1);
                            if (!reservationList.length) {
                                $('#reservationEventSliderBody >div.row').html('');
                                global.slideModalShow('#reservationEventSlider', '.page-header', 'F');
                            }
                            else {
                                $scope._processReservationTotalFee();
                            }
                            var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                            $scope.rv_scheduler.view(rv_scheduler.viewName());
                        });
                    });
                };
                $scope.cancelReservation = function (reservationId) {
                    dialogService.showDialog("Cancel Reservation", "Do you want to cancel the reservation ?").then(function () {
                        API.delete("/Reservation/ReservationCancel/" + reservationId).then(function (data) {
                            //refresh reservation
                            if (global.openedSliderQue.indexOf("#reservationEventSlider") > -1) {
                                $('#reservationEventSliderBody >div.row').html('');
                                global.slideModalShow('#reservationEventSlider', '.page-header', 'F');
                            }
                            else if (global.openedSliderQue.indexOf("#reservationReadOnlySlider") > -1) {
                                global.slideModalShow('#reservationReadOnlySlider', '.page-header', 'M');
                            }
                            
                            var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                            $scope.rv_scheduler.view(rv_scheduler.viewName());
                        });
                    });
                };

                //cancel & refund - WIP
                var cancelConfirmParams = {};
                $scope._cancelRefundModel = {};
                $scope.reviewRefundReservation = function (params) {
                    //console.log(params);
                    var dialogOptions = {
                        YesLabel: "Cancel This Reservation",
                        NoLabel: "Close",
                        ShowAllSeriesButton: params.IsBulkPayment ? true : false,
                        AllSeriesLabel: "Cancel All Series",
                        HideYesButton: params.IsEntireLocation === true ? true : false
                    };

                    var cancelHtml = "Do you want to cancel the reservation?";
                    cancelConfirmParams = {};

                    customDialogService.showDialog("Cancel & Refund Reservation(s)", cancelHtml, dialogOptions)
                        .then(function (res) {

                            cancelConfirmParams = {
                                PaymentGuid: params.PaymentGuid,
                                ReservationId: params.ReservationId
                            };

                            if (res === true) {
                                // all series
                                cancelConfirmParams.IsGroupRefund = true;
                            }
                            else {
                                //single
                                cancelConfirmParams.IsGroupRefund = false;
                            }

                            // API.get cancel & refund details
                            $scope._cancelRefundModel = params;

                            API.getWithParams("/Reservation/ReservationRefundDetailCheck", cancelConfirmParams).then(function (data) {
                                $scope._cancelRefundModel.ReservationCheckList = data.Data.ReservationDetailCheckModel;
                                $scope._cancelRefundModel.MaxRefundAmount = data.Data.ReservationSummaryCheckModel.MaxRefundAmount;
                                $scope._cancelRefundModel.RefundAmount = data.Data.ReservationSummaryCheckModel.MaxRefundAmount;
                                $scope._cancelRefundModel.IsGroupRefund = cancelConfirmParams.IsGroupRefund;
                                global.slideModalShow('#revRefundReviewSlider', '.page-header', 'M');
                            }, function (err) {
                                $scope._cancelRefundModel.ReservationCheckList = [];
                                $scope._cancelRefundModel.MaxRefundAmount = 0;
                                $scope._cancelRefundModel.RefundAmount = 0;
                                $scope._cancelRefundModel.IsGroupRefund = false;
                            });                            
                    });
                };

                $scope.cancelAndRefundReservation = function (params) {
                    var model = {
                        ReservationId: params.ReservationId,
                        PaymentGuid: params.PaymentGuid,
                        IsGroupRefund: params.IsGroupRefund,
                        RefundAmount: params.RefundAmount //params.MaxRefundAmount
                    };

                    API.post("/Reservation/CancelAndRefundReservation", JSON.stringify(model)).then(function (data) {
                        //success msg
                        if (global.openedSliderQue.indexOf("#revRefundReviewSlider") > -1) {
                            global.slideModalShow('#revRefundReviewSlider', '.page-header', 'M');
                        }
                        if (global.openedSliderQue.indexOf("#reservationReadOnlySlider") > -1) {
                            global.slideModalShow('#reservationReadOnlySlider', '.page-header', 'M');
                        }
                        //refresh reservation calendar
                        try {
                            var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                            $scope.rv_scheduler.view(rv_scheduler.viewName());
                        } catch (e) {

                        }
                        
                    });
                }

                $scope._processReservationTotalFee = function () {
                    //$scope._recurringDateList is required
                    if (!$scope._recurringDateList || !$scope._recurringDateList.length) {
                        return false;
                    }
                    var sum = 0.00;
                    if ($("#_reserveEntireLocation").prop("checked")) {
                        sum = $scope._revFeeSummary.ReservationFee;
                    }
                    else {
                        for (var i = 0; i < $scope._recurringDateList.length; i++) {
                            if ($scope._recurringDateList[i].IsValid) {
                                sum += $scope._recurringDateList[i].ReservationCharge;
                            }
                        }
                    }
                    
                    $scope._calculateReservationFee(sum);
                };
                //Adjust EndOn Date (UNTIL) according to EndDate
                $scope._adjustRecUntilDate = function (endDate, rule) {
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
            },
            resetScopeFlags: function ($scope) {
                $("#_reserveEntireLocation").prop("checked", false);
                $("#_reserveFullDay").prop("checked", false);
                $scope._reserveEntireLocation = false;
                $scope._reserveFullDay = false;
            }
        }
        return scheduler;
    }]);
})(angular.module('AdminCoachModuleSPA'));