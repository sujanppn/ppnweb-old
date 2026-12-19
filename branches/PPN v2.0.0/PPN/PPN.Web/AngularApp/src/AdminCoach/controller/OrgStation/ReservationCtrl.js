
(function (module) {
    

    module.controller('ReservationSchedulerCtrl',
        ['$scope', 'API', 'dialogService', '$location', 'ReservationService', '$timeout', 'alertService', 'localStorageService', 'customDialogService',
            '$filter', 'lookup_LocationList', 'ReservationUtility', '$compile', '$timeout', 'OrgRoleService',
        function ($scope, API, dialogService, $location, ReservationService, $timeout, alertService, localStorageService, customDialogService, $filter,
            lookup_LocationList, ReservationUtility, $compile, $timeout, OrgRoleService) {

            window.document.title = "Reservation";
            var _orgId = localStorageService.getOrgId();

            var path = $location.search();
            var psOrgId, psLocId, psId;
                        
            $scope._currentSport = localStorageService.getCurrentSport();
            $scope._myUserId = localStorageService.userId;

            $scope._locationList = [];
            $scope._stationTypeList = [];
            $scope._locationList = lookup_LocationList.data.Data;
            
            $scope._filter = {
                LocationId: null,
                ReservationStatus: "",
                Stations: [],
                StartTime: "08:00 AM",
                EndTime: "08:00 PM",
                StationTypeId: "",
                TimeZone: "Central Standard Time",
                Offset: -300,
                FeePerThirtyMinutes: 0.00,
                FeePerDay: 0.00
            };
            
            $scope._isStationTypeChanged = false;

            var setCurrentFilter = function (location, stations) {
                location = location || global.getMatchedPropertyByProperty($scope._locationList, "LocationId", $scope._filter.LocationId, null);

                $scope._isLocationChanged = true;
                $scope._filter.LocationId = location.LocationId;
                $scope._filter.StartTime = location.OpeningHour;
                $scope._filter.EndTime = location.ClosingHour;
                $scope._filter.TimeZone = location.TimeZone;
                $scope._filter.Offset = location.Offset;
                $scope._filter.FeePerThirtyMinutes = location.FeePerThirtyMinutes;
                $scope._filter.FeePerDay = location.FeePerDay;

                $scope._stationTypeList = location.StationTypeJson;
                if ($scope._stationTypeList.length) {
                    $scope._filter.StationTypeId = ""; //$scope._stationTypeList[0].StationTypeId;
                }
                else {
                    $scope._filter.StationTypeId = "";
                }

                if (stations && stations.length) {
                    $scope._filter.Stations = stations;
                }
                else {
                    $scope._filter.Stations = [];
                }
            }

            //reserve public station case
            if (path && path.psId && path.psOrgId && path.psLocId) {
                psOrgId = path.psOrgId;
                psLocId = path.psLocId;
                psId = path.psId;
                
                if (_orgId == psOrgId) {
                    if ($scope._locationList && $scope._locationList.length > 0) {
                        var thisLocation = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", psLocId);
                        var stations = [];
                        stations.push({
                            StationId: parseInt(psId)
                        });
                        setCurrentFilter(thisLocation, stations);
                    }
                }
                else {
                    //change selected org & reload
                    OrgRoleService.setCurrentOrg(psOrgId);
                }
            }
            else {
                if ($scope._locationList && $scope._locationList.length > 0) {
                    var defaultLocation = $scope._locationList[0];
                    var stations = [];
                    if (defaultLocation.StationIds) {
                        var stationIdArray = defaultLocation.StationIds.split(",");
                        //console.log(stationIdArray);
                        for (var i = 0; i < stationIdArray.length; i++) {
                            stations.push({
                                StationId: parseInt(stationIdArray[i])
                            });
                        }
                    }
                    setCurrentFilter(defaultLocation, stations);
                }
            }

            $scope.dummyOrgLogoURL = '/Content/assets/images/ppn/logo-invert.png';
            $scope.dummyOrgLogoURLForReadOnly = '/Content/images/dummy-org-img.jpg';
            // Reservation scheduler service
            var schedulerFilters = {};

            var initLocationOptions = function () {
                $scope.location_kOptions = {
                    dataSource: {
                        transport: {
                            read: function (e) {
                                API.get("/organization/GetTeamSelectBySeasonId/" + _seasonId).then(function (data) {
                                    if (data.Data) {
                                        e.success(data.Data);
                                    }
                                });
                            }
                        }
                    },
                    dataTextField: "LocationName",
                    dataValueField: "LocationId",
                    headerTemplate: '<div class="dropdown-header"></div>',
                    valueTemplate: '<div class="clearfix">' +
                                    '<div class="pull-left" style="max-width:20%"><img class="thumbnail" src="http://192.168.88.26:83/Content/images/dummy-profile-img.png" alt="" style="width:35px;height:35px; padding:2px"/></div>' +
                                    '<div class="pull-left" style="width:80%">' +
                                        '<div class="nTitle fs-15">FC Dallas Stadium</div>' +
                                        '<div class="info">123 Main Street, Dallas, TX 75000</div>' +
                                    '</div>' +
                               '</div>',
                    height: 400,
                    template: function (dataItem) {
                        var img = (dataItem.Thu !== '') ? dataItem.RosterPhoto : dummyImage;

                        var template = '<div class="tracker-select my-team-ko-wrapper clearfix"><span class="k-state-default tracker-tauko my-team-ko-tauko">' +
                            '<img class="img-thumbnail" src=\"' + img + '\" alt=\"\" /></span>' +
                            '<span class="k-state-default tracker-jiu"><h3>{{dataItem.SeasonTeamName}}</h3></span></div>';

                        return template;
                    }
                };
            };
            initLocationOptions();

            $scope._userMustPayReservation = true;
            var getUserPaymentOption = function (params) {
                params = params || {
                    organizationId: _orgId,
                    settingName: "UserMustPayReservation"
                };
                return API.getWithParams("/Reservation/GetOrganizationSettingValue", params);
            }
            //call this to enable auto pay job option
            getUserPaymentOption().then(function (data) {
                if (data.Data) {
                    $scope._userMustPayReservation = data.Data["Value"];
                }
                else {
                    $scope._userMustPayReservation = true;
                }
            });

            $scope.TimeZoneLookUpList = ReservationService.getTimeZoneLookUpList();
            $scope.schedulerOptions = ReservationService.getSchedulerOptions($scope, schedulerFilters);
            // common service
            ReservationService.commonMethods($scope);
            $scope.onLocationChange = function () {

                setCurrentFilter();

                var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                var sd = new Date(moment.utc().format("YYYY/MM/DD ") + $scope._filter.StartTime);
                var ed = new Date(moment.utc().format("YYYY/MM/DD ") + $scope._filter.EndTime);
                var isFullDayView = ($("#rv_scheduler .k-scheduler-fullday > a")[0].innerText === "SHOW BUSINESS HOURS");
                //set the scheduler options
                rv_scheduler.options.workDayStart = sd;
                rv_scheduler.options.workDayEnd = ed;
                rv_scheduler.options.showWorkHours = true;
                $.when($scope.rv_scheduler.resources[0].dataSource.read()).done(function () {
                    //var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                    $scope.rv_scheduler.view(rv_scheduler.viewName());
                    
                    if (isFullDayView) {
                        $("#rv_scheduler .k-scheduler-fullday > a").trigger("click");
                    }
                    
                });
            }
            $scope.getReservationByStatus = function () {
                $scope._isLocationChanged = false;
                $.when($scope.rv_scheduler.resources[0].dataSource.read()).done(function () {
                    var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                    $scope.rv_scheduler.view(rv_scheduler.viewName());
                });
            }
            $scope.filterReservationCalendar = function (isStationTypeChanged) {
                
                $scope._isLocationChanged = false;
                $scope._isStationTypeChanged = isStationTypeChanged || false;
                var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                var sd = new Date(moment.utc().format("YYYY/MM/DD ") + $scope._filter.StartTime);
                var ed = new Date(moment.utc().format("YYYY/MM/DD ") + $scope._filter.EndTime);
                var isFullDayView = ($("#rv_scheduler .k-scheduler-fullday > a")[0].innerText === "SHOW BUSINESS HOURS");
                //set the scheduler options
                rv_scheduler.options.workDayStart = sd;
                rv_scheduler.options.workDayEnd = ed;
                rv_scheduler.options.showWorkHours = true;
                
                $.when($scope.rv_scheduler.resources[0].dataSource.read()).done(function () {
                    $scope.rv_scheduler.view(rv_scheduler.viewName());
                    //rv_scheduler.view(rv_scheduler.view().name);
                    
                    if (isFullDayView) {
                        setTimeout(function () {
                            $("#rv_scheduler .k-scheduler-fullday > a").trigger("click");
                        }, 1000);
                    }
                });
            }
            
            $scope.getReservationTypeNameById = function (id) {
                return global.getMatchedPropertyByProperty($scope.reservationTypeDataSource, 'ReservationTypeId', id, 'ReservationTypeName') || "";
            }

            // template for order confirmation window
            var getConfirmationOrderTemplate = function (revObj, stationHtml) {

                var discountHtml = '';
                if ($scope._revFeeSummary.DiscountAmount > 0) {
                    discountHtml = 
                    '<tr>' +
                        '<td>' +
                            '<span style="width: 250px; border: 1px solid transparent; text-align:left;" class="info">Discount amount</span>' +
                            '<span class="info fs-14  padding-bottom-5" style="border: 1px solid transparent; min-width:120px;">(' + $filter('currency')($scope._revFeeSummary.DiscountAmount) + ')</span>' +
                        '</td>' +
                    '</tr>';
                }

                var orderTemplate =
                '<div>' +
                    '<style>' +
                        'th,td{' +
                            'text-align : left' +
                        '}' +
                    '</style>' +
                    '<h3 class="margin-top-0 margin-bottom-10">Reservation Summary</h3>' +
                    '<div class="padding-10 margin-bottom-10" style="background: rgb(249, 249, 249);">' +
                        '<div class="clearfix">' +
                            '<label class="pull-left margin-right-10">Title :</label>' +
                            '<span class="pull-left">' + revObj.title + '</span>' +
                        '</div>' +
                        '<div class="clearfix">' +
                            '<label class="pull-left margin-right-10">Reservation Type :</label>' +
                            '<span class="pull-left fs-13">' + $scope.getReservationTypeNameById(revObj.reservationTypeId) + '</span>' +
                        '</div>' +
                        '<div class="clearfix">' +
                            '<label class="pull-left margin-right-10">Timezone :</label>' +
                            '<span class="pull-left">' + revObj.timezone + '</span>' +
                        '</div>' +
                        '<div class="clearfix">' +
                            '<label class="pull-left margin-right-10">Location :</label>' +
                            '<span class="pull-left">' + revObj.location + '</span>' +
                        '</div>' +
                    '</div>' +
                '</div>' +
                '<div class="table-responsive">' +
                    '<table class="table table-bordered table-striped">' +
                        '<thead>' +
                            '<tr style="background-color: #edeef1;">' +
                                '<td width="20">S.N.</td>' +
                                '<td>Activity Area</td>' +
                                '<td>Reservation Date</td>' +
                                '<td>Reservation Time</td>' +
                                '<td>Amount</td>' +
                            '</tr>' +
                        '</thead>' +
                        '<tbody>' + stationHtml + '</tbody>' +
                    '</table>' +
                '</div>' +
                '<div class="table-responsive">' +
                    '<table class="sm-table pull-right">' +
                        '<tr>' +
                            '<td>' +
                                '<span style="width: 250px; border: 1px solid transparent; text-align:left;" class="info">Reservation fee</span>' +
                                '<span class="info fs-14" style="border: 1px solid transparent;  min-width:120px;">' + $filter('currency')($scope._revFeeSummary.ReservationFee) + '</span>' +
                            '</td>' +
                        '</tr>' +
                        '<tr>' +
                            '<td>' +
                                '<span style="width: 250px; border: 1px solid transparent; text-align:left;" class="info">Credit card processing and handling fee</span>' +
                                '<span class="info fs-14" style="border: 1px solid transparent; min-width:120px;">' + $filter('currency')(($scope._revFeeSummary.CreditCardFee + $scope._revFeeSummary.TransactionFee)) + '</span>' +
                            '</td>' +
                        '</tr>' +
                        discountHtml +
                        '<tr style="border-top:1px solid #ccc;margin-top: 5px;">' +
                            '<td>' +
                                '<span style="width: 250px; margin-top: 5px; border: 1px solid transparent; text-align:left;" class="info fs-16"><label><b>Total Amount</b></label></span>' +
                                '<span style="margin-top: 5px; border: 1px solid transparent; min-width:120px;" class="info fs-16">' +
                                    '<b>' +
                                        '<span class="fs-20">$</span>' +
                                        '<span class="fs-18">' + $filter('number')($scope._revFeeSummary.TotalAmount, 2) + '</span>' +
                                    '</b>' +
                                '</span>' +
                            '</td>' +
                        '</tr>' +
                    '</table>' +
                '</div>' +
                '<div class="clearfix"></div><br/>';

                return orderTemplate;
            }

            var getStationRowHtml = function (recurringDateList, i) {
                var isEntireLocation = $("#_reserveEntireLocation").prop("checked") || ($scope.reservationEditModel && $scope.reservationEditModel.IsEntireLocation);
                var tempStationRowHtml =
                '<tr>' +
                    '<td style="padding-right:0px;">' + (i + 1) + '. </td>' +
                    '<td>' + recurringDateList[i].StationName + '</td>' +
                    '<td class="fs-13">' + moment.utc(recurringDateList[i].StartDate).format("ddd MMM DD, YYYY") + '</td>' +
                    '<td class="fs-13">' +
                        '<span>' + moment.utc(recurringDateList[i].StartDate).format("h:mm A") + '</span>' +
                        '<span> - </span>' +
                        '<span>' + moment.utc(recurringDateList[i].EndDate).format("h:mm A") + '</span>' +
                    '</td>' +
                    '<td class="padding-left-15">' +
                        (isEntireLocation ? '' : $filter('currency')(recurringDateList[i].ReservationCharge)) +
                    '</td>' +
                '</tr>';
                return tempStationRowHtml;
            }

            var isMultipleReservationCase = function (list) {
                
                if (list.length <= 1) {
                    return false;
                }

                var unique = {};
                var distinct = [];
                var isMultiple = true;

                for (var i in list) {
                    if (typeof (unique[list[i].StartDate]) === "undefined") {
                        distinct.push(list[i].StartDate);
                    }
                    unique[list[i].StartDate] = 0;
                }
                
                if (list.length === distinct.length) {
                    isMultiple = false;
                }

                return isMultiple;
            }

            // Pay only suucess callback
            var callBackOnPaymentSuccess = function (obj) {

                //$('#reservationEventSliderBody > div.row').html('');
                try {
                    $('.k-overlay').detach();
                } catch (e) {

                }
                global.slideModalShow('#reservationReadOnlySlider', '.page-header', 'M');
                //global.slideModalShow('#reservationEventSlider', '.page-header', 'MF');
                //var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                //$scope.rv_scheduler.view(rv_scheduler.viewName());
                $scope.rv_scheduler.dataSource.read();
            }

            var callBackOnBookAndPaySuccess = function (obj) {
                $('#reservationEventSliderBody >div.row').html('');
                global.slideModalShow('#reservationEventSlider', '.page-header', 'F');
                var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                //$scope.rv_scheduler.view(rv_scheduler.viewName());
                $scope.rv_scheduler.dataSource.read();
                //rv_scheduler.kendoScheduler("refresh");
            }

            //Pay only - edit view
            $scope.payNow = function (revDetail) {

                if (!revDetail.title) {
                    alertService.showDialog("Invalid Data", "Reservation title is required.");
                    return;
                }

                var evtPaySlider = function () {
                    var revObj = {};
                    angular.copy(revDetail, revObj);
                    revObj.userMustPayReservation = $scope._userMustPayReservation;
                    revObj.isBookAndPay = false;
                    revObj.isBulkPay = false;
                    revObj.groupFee = 0;
                    revObj.reservationIdArray = [];
                    if (revDetail.reservationGroupJson && revDetail.reservationGroupJson.length) {
                        revObj.isBulkPay = true;
                        for (var i = 0; i < revDetail.reservationGroupJson.length; i++) {
                            revObj.groupFee += revDetail.reservationGroupJson[i].Amount;
                            revObj.reservationIdArray.push(revDetail.reservationGroupJson[i].ReservationId);
                        }
                    }
                    else {
                        revObj.reservationIdArray.push(revDetail.reservationId);
                    }

                    $scope.$broadcast('openReservationPaymentSlider', revObj, callBackOnPaymentSuccess);
                }
                
                getUserPaymentOption().then(function (data) {
                    if (data.Data) {
                        $scope._userMustPayReservation = data.Data["Value"];
                    }
                    else {
                        $scope._userMustPayReservation = true;
                    }
                });

                if ($scope.isRecRuleChanged) {
                    //check availability
                    $scope.getRecurringDatesByRule({
                        'StationId': revDetail.stationId,
                        'StationName': revDetail.stationName,
                        'StartDate': revDetail.startDate,
                        'EndDate': revDetail.endDate,
                        'RecurrenceRule': revDetail.recurrenceRule,
                        'IsRequest': false,
                        'ReservationId': 0
                    }, evtPaySlider);
                }
                else {
                    evtPaySlider();
                }

            }
            
            //Pay only - read only view
            $scope.payOnly = function (reservation) {

                var revDetail = {};

                // copy all properties & make 1st char lowercase
                for (var k in reservation) {
                    revDetail[(k.charAt(0).toLowerCase() + k.substr(1))] = reservation[k];
                };

                if (!revDetail.title) {
                    alertService.showDialog("Invalid Data", "Reservation title is required.");
                    return;
                }

                var evtPaySlider = function () {
                    var revObj = {};
                    angular.copy(revDetail, revObj);
                    revObj.userMustPayReservation = $scope._userMustPayReservation;
                    revObj.isBookAndPay = false;
                    revObj.isBulkPay = revDetail.recurrenceRule ? true : false;
                    revObj.reservationIdArray = [];
                    revObj.groupFee = 0;
                    revObj.recurringDateList = [];

                    revObj.isEntireLocation = false;
                    revObj.isWholeDay = false;
                    revObj.isBulkPayment = false;

                    if (revDetail.reservationGroupJson && revDetail.reservationGroupJson.length) {
                        if (revObj.reservationGroupJson.length > 1) {
                            revObj.isBulkPay = true;
                        }
                        for (var i = 0; i < revDetail.reservationGroupJson.length; i++) {
                            revObj.groupFee += revDetail.reservationGroupJson[i].ReservationCharge;
                            revObj.reservationIdArray.push(revDetail.reservationGroupJson[i].ReservationId);
                        }
                    }
                    else {
                        revObj.reservationIdArray.push(revDetail.reservationId);
                    }

                    $scope.$broadcast('openReservationPaymentSlider', revObj, callBackOnPaymentSuccess);
                }

                getUserPaymentOption().then(function (data) {
                    if (data.Data) {
                        $scope._userMustPayReservation = data.Data["Value"];
                    }
                    else {
                        $scope._userMustPayReservation = true;
                    }
                });

                evtPaySlider();

            }

            // continue reservation
            $scope.bookAndPay = function (revDetail) {

                if (!revDetail.title) {
                    alertService.showDialog("Invalid Data", "Reservation title is required.");
                    return;
                }

                var evtPaySlider = function () {
                    var revObj = {};
                    var isReservationEmpty = true;
                    angular.copy(revDetail, revObj);
                    revObj.userMustPayReservation = $scope._userMustPayReservation;
                    revObj.isBookAndPay = true;
                    revObj.isBulkPay = revDetail.recurrenceRule ? true : false;
                    revObj.reservationIdArray = [];
                    revObj.groupFee = 0;
                    revObj.recurringDateList = [];

                    revObj.isEntireLocation = false;
                    revObj.isWholeDay = false;
                    revObj.isBulkPayment = false;

                    var stationHtml = '';                    
                    for (var i = 0; i < $scope._recurringDateList.length; i++) {
                        if ($scope._recurringDateList[i].IsValid) {
                            revObj.groupFee += $scope._recurringDateList[i].ReservationCharge;
                            isReservationEmpty = false;
                            revObj.recurringDateList.push({
                                StationId: $scope._recurringDateList[i].StationId,
                                StartDate: $scope._recurringDateList[i].StartDate,
                                EndDate: $scope._recurringDateList[i].EndDate,
                                ReservationCharge: $scope._recurringDateList[i].ReservationCharge,
                                StationName: $scope._recurringDateList[i].StationName,
                                UserMustPay24Hour: $scope._recurringDateList[i].UserMustPay24Hour || false
                            });

                            stationHtml += getStationRowHtml($scope._recurringDateList, i);
                        }
                    }

                    //bulk payment
                    revObj.isBulkPayment = isMultipleReservationCase($scope._recurringDateList);

                    // Reserve entire location case
                    if ($("#_reserveEntireLocation").prop("checked")) {
                        revObj.isBulkPay = true;
                        revObj.groupFee = $scope._revFeeSummary.ReservationFee;
                        revObj.isEntireLocation = true;
                        revObj.isBulkPayment = true;
                        if ($("#_reserveFullDay").prop("checked")) {
                            revObj.isWholeDay = true;
                        }
                    }

                    if (revObj.recurringDateList.length > 1) {
                        revObj.isBulkPay = true;
                        //revObj.groupFee = $scope._revFeeSummary.ReservationFee;
                    }

                    //reccurence case for UserMustPay = true
                    if (revDetail.recurrenceRule && $scope._userMustPayReservation) {
                        revObj.isBulkPayment = true;
                    }

                    if (!isReservationEmpty) {
                        // review order
                        var orderTemplate = getConfirmationOrderTemplate(revObj, stationHtml);
                        
                        var dialogOptions = { YesLabel: "CONTINUE", NoLabel: "CANCEL" };

                        customDialogService.showDialog("Review Your Reservation", orderTemplate, dialogOptions)
                        .then(function () {
                            //yes
                            $('.k-overlay').detach();
                            $scope.$broadcast('openReservationPaymentSlider', revObj, callBackOnBookAndPaySuccess);
                        });

                        setTimeout(function () {
                            $('#myDialogWindow').css({ 'max-height': $(window).height() - 100 });
                            $('#myDialogWindow').css({ 'margin-bottom':50 });
                        }, 1000);
                    }
                    /*if (!isReservationEmpty) {
                        //open confirmation slider
                        $scope.revObj = revObj;
                        global.slideModalShow('#revConfirmationSlider', '.page-header', 'M');

                    }*/
                    else {
                        alertService.showDialog("Invalid Data", "Reservation date/time is not valid.");
                        return;
                    }
                }

                getUserPaymentOption().then(function (data) {
                    if (data.Data) {
                        $scope._userMustPayReservation = data.Data["Value"];
                    }
                    else {
                        $scope._userMustPayReservation = true;
                    }
                });

                if ($scope.isRecRuleChanged) {
                    //check availability
                    $scope._checkAvailability({
                        'StationId': revDetail.stationId,
                        'StationName': revDetail.stationName,
                        'StartDate': revDetail.startDate,
                        'EndDate': revDetail.endDate,
                        'RecurrenceRule': revDetail.recurrenceRule,
                        'IsRequest': false,
                        'ReservationId': 0,
                        'LocationId': revDetail.locationId
                    }, evtPaySlider);
                }
                else {
                    evtPaySlider();
                }
               
			}

		

            //slider
            $scope._continueAfterConfirmation = function (revObj) {
                $scope.$broadcast('openReservationPaymentSlider', revObj, callBackOnBookAndPaySuccess);
			}
			
			// PayNow Option
			$scope._directPayNow = function (revObj) {
				if (revObj.ReservationId) {
					var params = {
						ReservationId: revObj.ReservationId
					};
					API.getWithParams('/Reservation/GetReservationDetail', params, { ShowLoader: true }).then(function (data) {
						if (data = data.Data) {
							var inputObj = data;
						}
						$scope.$broadcast('openCreditCardInfoSlider', inputObj);
					});
				}
			}

            var isBulkUpdateReservation = function () {
                if ($scope.reservationEditModel.IsEntireLocation) {
                    return true;
                }
                else {
                    return ($scope.reservationEditModel.IsBulkPayment && $("#isBulkUpdateReservation").prop("checked"));
                }
            }

            var reservationUpdate = function (rev) {
                
                //var saveUrl = "/Reservation/ReservationUpdate";
                var saveUrl = "/Reservation/ModifyReservation";
                var saveObj = {};
                saveObj.ReservationId = rev.reservationId;
                saveObj.Title = rev.title;
                saveObj.ReservationTypeId = rev.reservationTypeId;
                saveObj.StartDate = rev.startDate;
                saveObj.EndDate = rev.endDate;
                saveObj.Description = rev.description;
                saveObj.StationId = rev.stationId;
                saveObj.IsBulkUpdate = isBulkUpdateReservation();

                API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
                    callBackOnBookAndPaySuccess();
                }, function (res) {
                    $scope.rv_scheduler.dataSource.read();
                });
            }

            //update case
            $scope.updateReservation = function (revDetail) {
                if (!revDetail.title) {
                    alertService.showDialog("Invalid Data", "Reservation title is required.");
                    return;
                }

                var revUpdate = function () {
                    var revObj = {};
                    angular.copy(revDetail, revObj);
                    revObj.groupFee = 0;
                    revObj.recurringDateList = [];

                    var stationHtml = '';
                    var isReservationEmpty = true;
                    var isBulkUpdateValid = true;

                    if (isBulkUpdateReservation()) {
                        for (var i = 0; i < $scope._recurringDateList.length; i++) {
                            if ($scope._recurringDateList[i].IsValid) {
                                revObj.groupFee += $scope._recurringDateList[i].ReservationCharge;
                                isReservationEmpty = false;
                                revObj.recurringDateList.push({
                                    StationId: $scope._recurringDateList[i].StationId,
                                    StartDate: $scope._recurringDateList[i].StartDate,
                                    EndDate: $scope._recurringDateList[i].EndDate,
                                    ReservationCharge: $scope._recurringDateList[i].ReservationCharge,
                                    StationName: $scope._recurringDateList[i].StationName,
                                    UserMustPay24Hour: $scope._recurringDateList[i].UserMustPay24Hour || false
                                });

                                // create tr for valid resrevation - review order dialog
                                stationHtml += getStationRowHtml($scope._recurringDateList, i);
                            }
                            else {
                                isBulkUpdateValid = false;
                            }
                        }

                        if (!isBulkUpdateValid) {
                            alertService.showDialog("Invalid Data", "Reservation date/time is not valid. Please choose valid datetime for all of your reservations.");
                            return;
                        }
                    }
                    else {
                        var sIdx = 0;
                        // update case
                        if (revObj.isBulkPayment) {
                            sIdx = global.getMatchedIndexByObject($scope._recurringDateList, 'ReservationId', revObj.reservationId);
                        }

                        if ($scope._recurringDateList[sIdx].IsValid) {
                            isReservationEmpty = false;
                            revObj.groupFee = $scope._recurringDateList[sIdx].ReservationCharge;
                            revObj.recurringDateList.push({
                                ReservationId: $scope._recurringDateList[sIdx].ReservationId,
                                StationId: $scope._recurringDateList[sIdx].StationId,
                                StartDate: $scope._recurringDateList[sIdx].StartDate,
                                EndDate: $scope._recurringDateList[sIdx].EndDate,
                                ReservationCharge: $scope._recurringDateList[sIdx].ReservationCharge,
                                StationName: $scope._recurringDateList[sIdx].StationName
                            });
                            revObj.TotalAmount = $filter('number')($scope._revFeeSummary.TotalAmount, 2).replace(",", "");

                            //station row html
                            stationHtml += getStationRowHtml($scope._recurringDateList, sIdx);
                        }
                        else {
                            alertService.showDialog("Invalid Data", "Reservation date/time is not valid.");
                            return;
                        }
                    }
                    
                    if (!isReservationEmpty) {
                        //review order template
                        var orderTemplate = getConfirmationOrderTemplate(revObj, stationHtml);

                        customDialogService.showDialog("Review Your Reservation", orderTemplate, { YesLabel: "UPDATE", NoLabel: "CANCEL" })
                        .then(function () {
                            //yes
                            $('.k-overlay').detach();
                            reservationUpdate(revObj);
                           
                            //$scope.$broadcast('updateReservationData', revObj, callBackOnBookAndPaySuccess);
                        });

                        setTimeout(function () {
                            $('#myDialogWindow').css({ 'max-height': $(window).height() - 50 });
                        }, 1000);

                    }
                    else {
                        alertService.showDialog("Invalid Data", "Reservation date/time is not valid.");
                        return;
                    }
                }

                revUpdate();
            }
            
            //Update date for paid reservations
            $scope.editPaidReservation = function (revDetail) {
                //global.slideModalShow('#rvDateUpdateSlider', '.page-header', 'M');
                //var reservation = $scope.scheduler.occurrenceByUid($scope._currenctUid);
                //$scope.rv_scheduler.editEvent(reservation);
            }

            //Station change
            var callbackFnStationSelect = function (station) {
                // update _recurringDateList
                $scope._recurringDateList[station.Index].StationId = station.StationId;
                $scope._recurringDateList[station.Index].StationName = station.StationName;
                $scope._recurringDateList[station.Index].IsValid = true;
                $scope._recurringDateList[station.Index].ReservationCharge = station.ReservationCharge;

                // Re-calculate fee summary
                $scope._processReservationTotalFee();

            }
            $scope.openStationChangeSelectSlider = function (idx, startDate, endDate) {
                
                var input = {
                    OrganizationId: _orgId,
                    LocationId: $scope._filter.LocationId,
                    StartDate: startDate,
                    EndDate: endDate,
                    Index: idx
                };
                $scope.$broadcast("openStationChangeSelectSlider", input, callbackFnStationSelect);
            }

            //Reservation request
            $scope.rv_request = {};
            $scope.reservationRequest = function () {

                if (!$scope.rv_request.title) {
                    alertService.showDialog("Error", "Reservation title is required.");
                    return;
                }
                if (!$scope._recurringDateList || !$scope._recurringDateList.length) {
                    alertService.showDialog("Invalid Data", "Reservation date/time is not valid.");
                    return;
                }

                var saveObj = {
                    Title: $scope.rv_request.title,
                    ReservationTypeId: $scope.rv_request.reservationTypeId,
                    StartDate: $scope.rv_request.startDate,
                    EndDate: $scope.rv_request.endDate,
                    TimeZone: $scope.rv_request.timezone,
                    Description: $scope.rv_request.description,
                    Amount: $scope.rv_request.amount,
                    StationId: $scope.rv_request.stationId,
                    OrganizationId: _orgId,
                    ReservationDateList: $scope._recurringDateList
                };
                var config = {
                    DefaultSuccessMessage: "Request sent successfully."
                };

                API.post("/Reservation/SendReservationRequest", JSON.stringify(saveObj), config).then(function (data) {
                    //refresh view
                    global.slideModalShow('#reservationRequestSlider', '.page-header');
                    var rv_scheduler = $("#rv_scheduler").data("kendoScheduler");
                    $scope.rv_scheduler.view(rv_scheduler.viewName());
                });
            }

            //WIP
            $scope._continueReservationRequest = function () {

            }
            
            //Reserve entire location
            $scope._reserveEntireLocation = false;
            $scope._reserveFullDay = false;
            var entireLocation = [];
            $scope.slotLastDate = "";
            $scope.slotLastStartTime = "";
            $scope.slotLastEndTime = "";
            
			var checkStationAvailability = function (input, callback) {
                var params = {
                    LocationId: input.LocationId,
                    ReservationDatesForLocation: input.StationList,
                    WholeDay: input.WholeDay,
                    IsEntireLocation: input.IsEntireLocation
                };
                var config = {
                    ShowSuccessMessage: false
                };

                API.post("/Reservation/GetLocationReservationDetail", JSON.stringify(params), config).then(function (data) {
                    data = data.Data
                    if (data) {
                        $scope._recurringDateList = data["ReservationFeeDetail"];
                        for (var i = 0; i < $scope._recurringDateList.length; i++) {
                            $scope._recurringDateList[i].Title = input.Title;
                        }

                        $scope._revFeeSummary = {
                            CreditCardFee: data['LocationFee'].CreditCardFee,
                            TransactionFee: data['LocationFee'].TransactionFee,
                            TotalAmount: data['LocationFee'].TotalAmount,
                            DiscountAmount: data['LocationFee'].DiscountAmount || 0.00,
                            ReservationFee: data['LocationFee'].ReservationCharge,
                            FeePerThirtyMinutes: data['LocationFee'].FeePerThirtyMinutes,
                            FeePerDay: data['LocationFee'].FeePerDay
                        };
                        
                        if (callback) {
                            callback();
                        }
                    }
                });
            }

            $scope.onChangeEntireLocationCheckbox = function (isEntireLocation, reservation, wholeDay, callback) {
                $scope.isRecRuleChanged = false;

                //store last changed datetime
                if (!wholeDay) {
                    $scope.slotLastDate = reservation.rvDate;
                    $scope.slotLastStartTime = reservation.rvStartTime;
                    $scope.slotLastEndTime = reservation.rvEndTime;
                }

                if (isEntireLocation) {
                    $scope._reserveEntireLocation = true;
                    $scope._reserveFullDay = wholeDay;
                    entireLocation = [];
                    
                    for (var i = 0; i < $scope.allStations.length; i++) {
                        entireLocation.push({
                            ReservationId: 0,
                            StationId: $scope.allStations[i].StationId,
                            StartDate: reservation.startDate,
                            EndDate: reservation.endDate,
                            RecurrenceRule: reservation.recurrenceRule
                        });
                    }

                    var input = {
                        StationList: entireLocation,
                        LocationId: reservation.locationId,
                        WholeDay: wholeDay,
                        IsEntireLocation: true
                    };

                    checkStationAvailability(input, callback);
                }
                else {
                    $scope._reserveEntireLocation = false;
                    $scope._reserveFullDay = false;
                    $scope.getRecurringDatesByRule({
                        'StationId': reservation.stationId,
                        'StationName': reservation.stationName,
                        'StartDate': reservation.startDate,
                        'EndDate': reservation.endDate,
                        'RecurrenceRule': reservation.recurrenceRule,
                        'IsRequest': false,
                        'ReservationId': reservation.reservationId
                    })
                }
            }

            //WIP
            var checkIfDateTimeIsUpdated = function (params) {
                return true;
                // compare with original data of reservation detail
                if (!params.StartDate || !params.EndDate) {
                    return true;
                }

                var isDatetimeChanged = false;
                var startDate = moment.utc(params.StartDate.toUpperCase(), "MM/DD/YYYY hh:mm A").toISOString();
                var endDate = moment.utc(params.EndDate.toUpperCase(), "MM/DD/YYYY hh:mm A").toISOString();
                
                if (startDate !== $scope.reservationEditModel.StartDate) {
                    isDatetimeChanged = true;
                }
                else if (endDate !== $scope.reservationEditModel.EndDate) {
                    isDatetimeChanged = true;
                }
                return isDatetimeChanged;
            }

            //Check Availability button
            $scope._checkAvailability = function (params, callback) {
                //console.log(params);
                $scope.isRecRuleChanged = false;
                if (params.ReservationId > 0 && params.ReservationId !== '0') {
                    
                    //bulk update case
                    if (isBulkUpdateReservation()) {
                        if (checkIfDateTimeIsUpdated(params)) {
                            var multipleStations = [];
                            for (var i = 0; i < $scope._recurringDateList.length; i++) {
                                multipleStations.push({
                                    ReservationId: $scope._recurringDateList[i].ReservationId,
                                    StationId: $scope._recurringDateList[i].StationId,
                                    StartDate: params.StartDate,
                                    EndDate: params.EndDate,
                                    RecurrenceRule: ""
                                });
                            }
                            var input = {
                                StationList: multipleStations,
                                LocationId: params.LocationId,
                                WholeDay: $scope.reservationEditModel.IsWholeDay,
                                IsEntireLocation: $scope.reservationEditModel.IsEntireLocation,
                                Title: params.Title
                            };
                            checkStationAvailability(input, callback);
                        }
                        else {
                            // update other details only - no API call
                            for (var i = 0; i < $scope._recurringDateList.length; i++) {
                                $scope._recurringDateList[i].Title = params.Title
                            }
                        }
                    }
                    // single update case
                    else {
                        //reset reservation list to initial state
                        angular.copy($scope.reservationEditModel.ReservationGroupJson, $scope._recurringDateList);

                        var multipleStations = [];
                        var idx = global.getMatchedIndexByObject($scope._recurringDateList, 'ReservationId', params.ReservationId);
                        
                        if (checkIfDateTimeIsUpdated(params)) {
                            ReservationService.checkReservationDateDetail($scope, params).then(function (data) {
                                $scope._recurringDateList[idx] = data.Data[0];
                                $scope._recurringDateList[idx].ReservationId = params.ReservationId;
                                $scope._recurringDateList[idx].Title = params.Title;
                                $scope._processReservationTotalFee();
                            });
                        }
                        else {
                            $scope._recurringDateList[idx].Title = params.Title;
                        }
                    }
                }
                else {
                    
                    if ($("#_reserveEntireLocation").prop("checked")) {
                        $scope.onChangeEntireLocationCheckbox(true, {
                            startDate: params.StartDate,
                            endDate: params.EndDate,
                            recurrenceRule: params.RecurrenceRule,
                            locationId: params.LocationId,
                            rvStartTime: params.rvStartTime,
                            rvEndTime: params.rvEndTime
                        }, $("#_reserveFullDay").prop("checked"), callback);
                    }
                    else if (isMultipleReservationCase($scope._recurringDateList)) {
                        var multipleStations = [];
                        for (var i = 0; i < $scope._recurringDateList.length; i++) {
                            if (!global.getMatchedPropertyByProperty(multipleStations, 'StationId', $scope._recurringDateList[i].StationId, null)) {
                                multipleStations.push({
                                    ReservationId: 0,
                                    StationId: $scope._recurringDateList[i].StationId,
                                    StartDate: params.StartDate,
                                    EndDate: params.EndDate,
                                    RecurrenceRule: params.RecurrenceRule
                                });
                            }
                        }

                        var input = {
                            StationList: multipleStations,
                            LocationId: params.LocationId,
                            WholeDay: false,
                            IsEntireLocation: false
                        };
                        checkStationAvailability(input, callback);
                    }
                    else {
                        $scope.getRecurringDatesByRule(params, callback);
                    }
                }
            }

            var callbackFnAddMultipleStation = function (data) {
                //console.log(data);
                for (var i = 0; i < data.length; i++) {
                    $scope._recurringDateList.push({
                        StartDate: moment.utc(data[i].StartDate, 'MM/DD/YYYY hh:mm A').toISOString(),
                        EndDate: moment.utc(data[i].EndDate, 'MM/DD/YYYY hh:mm A').toISOString(),
                        IsValid: true,
                        StationName: data[i].StationName,
                        Timezone: '',
                        StationId: data[i].StationId,
                        FeePerThirtyMinutes: 0.00,
                        ReservationCharge: data[i].ReservationCharge,
                        TransactionFee: 0.00,
                        CreditCardFee: 0.00,
                        TotalAmount: 0.00,
                        PaymentStatuId: null,
                        PaymentStatusName: '',
                        UserMustPay24Hour: false,
                        IsDiscountAvailable: false
                    });
                }

                // Re-calculate fee summary
                $scope._processReservationTotalFee();
            }
            $scope._addMultipleStationSlider = function (startDate, endDate) {
                var input = {
                    OrganizationId: _orgId,
                    LocationId: $scope._filter.LocationId,
                    StartDate: startDate,
                    EndDate: endDate,
                    StationIds: []
                };

                for (var i = 0; i < $scope._recurringDateList.length; i++) {
                    input.StationIds.push($scope._recurringDateList[i].StationId);
                }

                $scope.$broadcast("openAddMultipleStationSelectSlider", input, callbackFnAddMultipleStation);
            }

            //Station read only view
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

      
            //edit station & date
            var callBackOnEditStation = function (station) {
                //console.log(station);

                $scope.checkAvailableReservation(station).then(function (data) {
                    
                    var st = data.Data[0];
                    //console.log(st);

                    if (st.IsValid) {
                        //var matchedStationList = global.getMatchedListByProperty($scope._recurringDateList, "StationId", st.StationId);
                        for (var i = 0; i < $scope._recurringDateList.length; i++) {
                            if ($scope._recurringDateList[i].StationId === station.StationId && i !== station.Index) {
                                //validation logic
                                if (moment.utc(st.StartDate) < moment.utc($scope._recurringDateList[i].EndDate) && moment.utc(st.EndDate) > moment.utc($scope._recurringDateList[i].StartDate)) {
                                    st.IsValid = false;
                                    st.ReservationCharge = 0.00;
                                }
                            }
                        }
                    }

                    if (st.IsValid) {
                        // update _recurringDateList
                        $scope._recurringDateList[station.Index].StationId = st.StationId;
                        $scope._recurringDateList[station.Index].StationName = st.StationName;
                        $scope._recurringDateList[station.Index].StartDate = st.StartDate;
                        $scope._recurringDateList[station.Index].EndDate = st.EndDate;
                        $scope._recurringDateList[station.Index].IsValid = st.IsValid;
                        $scope._recurringDateList[station.Index].ReservationCharge = st.ReservationCharge;

                        // Re-calculate fee summary
                        $scope._processReservationTotalFee();

                        global.slideModalShow('#EditSelectedStationSlider', '.page-header', 'S');
                    }
                    else {
                        alertService.showDialog("Invalid Data", "Reservation is not valid for the given datetime.");
                    }
                    
                });
                
            }

            $scope.openEditStationSelectSlider = function (idx, station) {
                station.LocationId = $scope._filter.LocationId;
                station.Index = idx;
                //station.RestrictStations = [];
                //for (var i = 0; i < $scope._recurringDateList.length; i++) {
                //    station.RestrictStations.push($scope._recurringDateList[i]);
                //}
                $scope.$broadcast('openEditSelectedStationSlider', station, callBackOnEditStation);
            }

        }]);


    module.controller('ReservationPaymentCtrl',
        ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', '$filter', 'dialogService', '$interval', 'localStorageService',
            'alertService',
    function ($scope, API, $compile, $location, $timeout, CommonLookupService, $filter, dialogService, $interval, localStorageService, alertService) {

        var _orgId = localStorageService.getOrgId();

        $scope.cc = {};
        $scope.chkTermsPolicies = false;

        $scope._showCreditCardInfo = false;
        $scope._ccInfo = null;

        //timer variables
        var interval, timerSeconds, fnPaymentTimer;
        
        $scope.PPNlogo = baseURL + '/WebContent/Assets/images/logo-sm.png';
        var callbackFn;

        var init = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: 0,
                OrganizationId: 0,
                BillingAddressId: "",
                ReservationId: 0
            };
            $scope.reservationParams = {};
        }
        init();

        $scope.isCreditCardNumberValid = false;
        $scope._confirmationNumber = "";

        var initTimer = function () {
            // (seconds) used for interval repeat "10:00";
            timerSeconds = 600;
            $scope._timer = parseInt(timerSeconds / 60) + ":" + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));

            fnPaymentTimer = function () {
                timerSeconds -= 1;
                $scope._timer = '0' + parseInt(timerSeconds / 60) + ':' + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));

                if (timerSeconds === 0) {
                    alertService.showDialog("Payment session expired", "Your payment session has expired. You have go through the payment process again to complete it. ")
                    .then(function () {
                        //close payment dialog, clear object
						$scope.creditCardInfoReservationSliderCloseBtn();
                        init();
                    });
                }
            }
        }

        var startTimer = function () {
            interval = $interval(function () {
                fnPaymentTimer();
            }, 999, timerSeconds);
        }

        var stopTimer = function () {
            if (interval) {
                $interval.cancel(interval);
            }
        }

        // place your order - in use
        $scope.creditCardPayment = function () {

            stopTimer();
            if ($scope._revFeeSummary.TotalAmount <= 0)
                $scope.chkTermsPolicies = true;

            if (!$scope.chkTermsPolicies) {
                alertService.showDialog("Terms & Conditions", "Please accept terms & conditions to proceed.")
                .then(function () {
                    startTimer();
                });
                return;
            }

            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with your order?')
            .then(function () {
                //yes

                var saveUrl = "/Reservation/ReservationPayOnly";
                var saveObj = {
                    TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                    Remarks: "Reservation payment",
                    PaymentMethodSystemName: "CreditCard",
                    CardType: "",
                    CardHolderName: $scope.cc.CardName,
                    BillingAddressId: $scope.cc.BillingAddressId,
                    CardNumber: $scope.cc.CreditCardNumber, //($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
                    CardCvv2: $scope.cc.CardCvv2,
                    CardExpirationMonth: $scope.cc.CardExpirationMonth,
                    CardExpirationYear: $scope.cc.CardExpirationYear,
                    ReservationId: $scope.cc.ReservationId,
                    ReservationIdCsv: $scope.cc.ReservationIdCsv,
                    SaveCreditCard: $scope.cc.SaveCreditCard == true ? true : false,
                    CouponCode: $scope._couponCode || "",
                    IsEntireLocation: $scope.reservationParams.isEntireLocation || false,
                    IsWholeDay: $scope.reservationParams.isWholeDay || false,
                    IsBulkPayment: $scope.reservationParams.isBulkPayment || false
                };
                
                saveObj.CardId = ($scope._ccInfo && $scope._showCreditCardInfo === true) ? $scope._ccInfo.Id : 0;
                if (!$scope.reservationParams.userMustPayReservation) {
                    saveObj.SaveCreditCard = true;
                }

                if ($scope.reservationParams.isBookAndPay) {
                    saveUrl = "/Reservation/ReservationUpdate_V3";
                    
                    saveObj.Title = $scope.reservationParams.title;
                    saveObj.ReservationTypeId = $scope.reservationParams.reservationTypeId;
                    saveObj.StartDate = $scope.reservationParams.startDate;
                    saveObj.EndDate = $scope.reservationParams.endDate;
                    saveObj.TimeZone = $scope.reservationParams.timezone;
                    saveObj.Description = $scope.reservationParams.description;
                    saveObj.Amount = $scope.reservationParams.amount;
                    saveObj.StationId = $scope.reservationParams.stationId;
                    saveObj.OrganizationId = $scope.reservationParams.organizationId;
                    saveObj.ReservationDateList = $scope.reservationParams.recurringDateList;

                    if (!$scope.reservationParams.isBulkPay) {
                        saveObj.ReservationDateList[0].ReservationCharge = $scope.cc.ReservationChargeSingle;
                    }
                }
                                
                API.post(saveUrl, JSON.stringify(saveObj), { InformTimeout: 5000 }).then(function (data) {
                    
                    if (data.Data) {
                        if ($scope.reservationParams.userMustPayReservation) {
                            data.Data.IsPaid = true;
                        }
                        $scope._revPayResponse = data.Data;
                    }
                    else {
                        $scope._revPayResponse = null;
                    }
                    if ($scope._revFeeSummary.TotalAmount > 0)
                        $scope.paymentSuccessMsgSlider();
                    else if ($scope._revFeeSummary.TotalAmount <= 0)
                        location.reload();
                    
                });
            }, function () {
                //no
                startTimer();
            });
        }

        $scope.cashOrChequePayment = function () {
            return;
            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
            .then(function () {
                //yes
                var autoSignUpForEvent = ($scope.reservationParams.AutoSignUpForEvent === undefined || $scope.reservationParams.AutoSignUpForEvent === null) ? true : $scope.reservationParams.AutoSignUpForEvent;
                var saveObj = {
                    ReservationId: $scope.cc.ReservationId,
                    AutoSignUpForEvent: autoSignUpForEvent,
                    CouponCode: $scope._couponCode
                };
                var saveUrl = "/Scheduler/EventPaymentUpdateCashCheque";
                if ($scope.reservationParams.MultipleEvents === true) {
                    saveObj.ReservationIds = $scope.cc.ReservationIds;
                    saveUrl = "/Scheduler/MultipleEventPaymentUpdateCashCheque";
                }
                else {
                    saveObj.ReservationId = $scope.cc.ReservationId;
                }

                API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
					global.slideModalShow('#creditCardInfoReservationSlider', '.page-header', 'L');
                    setTimeout(function () { location.reload(); }, 500);
                });
            }, function () {
                //no
            });
        }

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }
        
		$scope.creditCardInfoReservationSliderCompExp = function () {
			global.slideModalMinMax('#creditCardInfoReservationSlider', '.page-header', 'S');
        }

		$scope.creditCardInfoReservationSliderCloseBtn = function () {
            stopTimer();
			global.slideModalShow('#creditCardInfoReservationSlider', '.page-header', 'S');
        }

        var getUserCreditCardInfo = function () {
            API.get("/License/CardNumberGet").then(function (data) {
                if (data.Data) {
                    if (data.Data.CardExpirationMonth) {
                        data.Data.CardExpirationMonthName = data.Data.CardExpirationMonth; //global.getMatchedPropertyByProperty(mapMonths, "Id", data.Data.CardExpirationMonth, "Value");
                    }
                    if (data.Data.CardExpirationYear) {
                        data.Data.CardExpirationFullYear = data.Data.CardExpirationYear; //(new Date()).getFullYear().toString().substring(0, 2) + data.Data.CardExpirationYear;
                    }
                    $scope._ccInfo = data.Data;
                    $scope._showCreditCardInfo = true;
                }
                else {
                    $scope._ccInfo = null;
                    $scope._showCreditCardInfo = false;
                }
            });
		}
		// DirectPay now Function call
		$scope.$on('openCreditCardInfoSlider', function (evt, args) {
			init();
			$scope.cc.TotalAmount = args.TotalAmount;
			$scope.chkTermsPolicies = false;
			$("#creditCardInfoReservationtikCCTermsAndPolicy").prop("checked", false);

			var size = $(window).width() < 768 ? 'F' : 'S';
			global.slideModalShow('#creditCardInfoReservationSlider', '.page-header', size);
			getAddressList(true);
			getUserCreditCardInfo();
			$scope.cc.ReservationId = args.ReservationId;
			$scope.cc.SaveCreditCard = true;

			$scope._discountAmount = 0;
			$scope._couponCode = "";
			$scope.showAddDiscountCoupon = true;

			stopTimer(); // stop previous instance if any
			initTimer();
			startTimer();
		});
                
        $scope.$on('openReservationPaymentSlider', function (evt, args, callback) {
            
            init();
            $scope.cc.TotalAmount = "";
            callbackFn = null;
            callbackFn = callback;
            
            $scope.chkTermsPolicies = false;
			$("#creditCardInfoReservationtikCCTermsAndPolicy").prop("checked", false);
            
            var size = $(window).width() < 768 ? 'F' : 'S';
			global.slideModalShow('#creditCardInfoReservationSlider', '.page-header', size);

            getAddressList(true);
            getUserCreditCardInfo();

            $scope.cc.ReservationId = args.reservationId;
            $scope.cc.ReservationIdCsv = "";
            $scope.cc.SaveCreditCard = true;
            
            $scope._discountAmount = 0;
            $scope._couponCode = "";
            $scope.showAddDiscountCoupon = true;
            //checkIfDiscountIsAllowed();

            //$scope.cc.TotalAmount = args.totalAmount;
            $scope.reservationParams = args;
            
            if (args.isBulkPay) {
                $scope._calculateReservationFee(args.groupFee);
                $scope.cc.TotalAmount = ($filter('number')($scope._revFeeSummary.TotalAmount, 2)).replace(",", "");
                if (args.reservationIdArray && args.reservationIdArray.length) {
                    $scope.cc.ReservationIdCsv = args.reservationIdArray.toString();
                }
            }
            else {
                $scope.getReservationFee();
            }

            stopTimer(); // stop previous instance if any
            initTimer();
            startTimer();
            
        });

        $scope.$on('updateReservationData', function (evt, args, callback) {

            init();
            $scope.cc.TotalAmount = "";
            callbackFn = null;
            callbackFn = callback;

            $scope.reservationParams = args;

            $scope.cc.TotalAmount = args.TotalAmount;
            $scope.cc.ReservationChargeSingle = args.recurringDateList[0].ReservationCharge;

            $scope.bookOnly();

        });

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

        // payment success msg
        $scope.paymentSuccessMsgSlider = function () {
            global.slideModalShow('#revPaymentMsgSlider', '.page-header', 'S');
        }

        var paymentSuccessMsgClose = function () {
			global.slideModalShow('#creditCardInfoReservationSlider', '.page-header', 'M');
            init();
            if (callbackFn) {
                callbackFn();
			}
			$scope.$emit('eventEmitedName', null);
            //setTimeout(function () { location.reload(); }, 1000);
        }

        $scope.revPaymentMsgSliderCompExp = function () {
            global.slideModalMinMax('#revPaymentMsgSlider', '.page-header', 'S');
        }

        $scope.revPaymentMsgSliderCloseBtn = function () {
            global.slideModalShow('#revPaymentMsgSlider', '.page-header', 'S');
            paymentSuccessMsgClose();
        }

        $scope.showHideCreditCardBtn = function () {
            $scope._showCreditCardInfo = !$scope._showCreditCardInfo;
        }

        //Address section
        var initAddress = function () {
            $scope._newAddress = {
                AddressId: 0,
                StreetNumber: '',
                StreetAddress: '',
                ApartmentSuite: '',
                City: '',
                StateProvince: '',
                ZipPostalCode: '',
                Country: '',
                AddressTypeId: '',
                AddressType: '',
                FirstName: "",
                LastName: "",
                PhoneNumber: "",
                Email: "",
                OrganizationId: 0
            };

            $scope.countryList = [];
            $scope.stateList = [];
            $scope.addressTypeList = [];
            $scope.addressList = [];
        }
        initAddress();

        var getCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.countryList = data;
                $scope._newAddress.Country = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
                $scope.onSelectedCountryChange($scope._newAddress.Country);
            });
        }

        $scope.onSelectedCountryChange = function (countryId) {
            if (!countryId) {
                return;
            }
            API.get("/Values/GetState/" + countryId).then(function (data) {
                $scope.stateList = data;
                $scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
            });
        }

        var getAddressList = function (init) {
            API.get("/Profile/GetBillingAddress").then(function (data) {
                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                if ($scope.addressList.length === 1) {
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
                if (init) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }

        var getAddressTypeList = function () {
            API.get("/Values/GetAddressType").then(function (data) {
                $scope.addressTypeList = data;
                var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
            });
        }

        getCountryList();
        getAddressTypeList();

        $scope._saveAddress = function () {
            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            });
        }

        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        }

        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        }


        ////Discount coupon
        $scope._discountAmount = 0;
        $scope.totalAmountBeforeDiscount = 0;
        $scope.showAddDiscountCoupon = false;
        $scope._isDiscountAllowed = false;
        $scope._couponCode = "";
        var checkIfDiscountIsAllowed = function () {
            API.get("/Reservation/GetReservationConfig/" + _orgId).then(function (data) {
                if (data) {
                    $scope._isDiscountAllowed = data.IsDiscountAvailable ? true : false;
                }
            });
        }
        
        $scope._applyDiscountCoupon = function () {
            
            if (!$scope._couponCode) {
                return;
            }

            var params = {
                OrganizationId: _orgId,
                CouponCode: $scope._couponCode,
                Amount: $scope.reservationParams.groupFee
            };
            API.getWithParams("/Reservation/ApplyCouponCode", params, { ShowLoader: true }).then(function (data) {
                data = data.Data
                if (data) {
                    $scope.totalAmountBeforeDiscount = $scope.cc.TotalAmount;
                    $scope.cc.TotalAmount = $filter('number')(data.TotalAmount, 2).replace(",", "");
                    $scope._discountAmount = $filter('number')(data.DiscountAmount, 2).replace(",", "");
                    $scope.reservationParams.groupFee = $filter('number')(data.ReservationChargeBeforeDiscount, 2).replace(",", "");
                    $scope.showAddDiscountCoupon = false;
                }
            }, function (res) {
                $scope._couponCode = "";
                $scope.showAddDiscountCoupon = true;
            });
        }

        $scope._removeDiscountCoupon = function () {
            $scope.cc.TotalAmount = $scope.totalAmountBeforeDiscount;
            $scope._discountAmount = 0;
            $scope._couponCode = "";
            $scope.showAddDiscountCoupon = true;
        }


        //Get Fee
        $scope.getReservationFee = function () {
            var params = {
                StationId: $scope.reservationParams.recurringDateList[0].StationId,
                StartDate: $scope.reservationParams.startDate,
                EndDate: $scope.reservationParams.endDate,
                RecurrenceRule: $scope.reservationParams.recurrenceRule || "",
                IsRequest: ($scope.reservationParams.requestId > 0 )? true : false,
                ReservationId: ($scope.reservationParams.reservationId > 0) ? $scope.reservationParams.reservationId : null
            };

            //var paramUrl = "?StationId=" + params.StationId + "&StartDate=" + params.StartDate + "&EndDate=" + params.EndDate + "&recurrenceRule=" + params.RecurrenceRule;
            var conf = {ShowLoader: false, ShowSuccessMessage: false};

            API.post("/Reservation/GetReservationFeeDetail", JSON.stringify(params), conf).then(function (data) {

                if (data.Data && data.Data.length) {
                    $scope.cc.TotalAmount = data.Data[0].TotalAmount;
                    $scope.cc.ReservationChargeSingle = data.Data[0].ReservationCharge;
                }
            });
        }

        global.sliderResize();

    }]);


    module.controller('StationChangeSelectCtrl', ['$scope', 'API', 'localStorageService',
    function ($scope, API, localStorageService) {

        var _orgId = localStorageService.getOrgId();
        //var _currentOrg = localStorageService.getCurrentOrg();
        $scope._availableStationList = [];
        $scope._selectedLocation = null;


        var getAvailableStationList = function (input) {
            var params = {
                OrganizationId: _orgId,
                LocationId: input.LocationId,
                StartDate: moment.utc(input.StartDate).format("MM-DD-YYYY hh:mm A"),
                EndDate: moment.utc(input.EndDate).format("MM-DD-YYYY hh:mm A")
            }
            API.getWithParams("/Reservation/GetAvailableStations", params).then(function (data) {
                $scope._availableStationList = data.Data;
            });
        }

        var callbackFn, args;

        $scope.selectStation = function (station) {
            global.slideModalShow('#stationChangeSelectSlider', '.page-header', 'S');

            station.LocationId = args.LocationId;
            station.StartDate = args.StartDate;
            station.EndDate = args.EndDate;
            station.Index = args.Index;
            callbackFn(station);
        }

        $scope.$on("openStationChangeSelectSlider", function (e, params, callback) {
            args = params;
            callbackFn = callback;
            getAvailableStationList(params)
            global.slideModalShow('#stationChangeSelectSlider', '.page-header', 'S');
        });

        $scope.stationChangeSelectSliderCloseBtn = function () {
            global.slideModalShow('#stationChangeSelectSlider', '.page-header', 'S');
            $('#stationChangeSelectSlider.popupSlide').removeAttr('size');
        };

        $scope.stationChangeSelectSliderCompExp = function () {
            global.slideModalMinMax('#stationChangeSelectSlider', '.page-header');
        };

    }]);


    module.controller('AddMultipleStationSelectCtrl', ['$scope', 'API', 'localStorageService',
    function ($scope, API, localStorageService) {

        var _orgId = localStorageService.getOrgId();
        $scope._availableStationList = [];
        $scope._selectedLocation = null;
        $scope._selectAllMultipleStation = false;

        var getAvailableStationList = function (input) {
            var params = {
                OrganizationId: _orgId,
                LocationId: input.LocationId,
                StartDate: moment.utc(input.StartDate).format("MM-DD-YYYY hh:mm A"),
                EndDate: moment.utc(input.EndDate).format("MM-DD-YYYY hh:mm A")
            }
            API.getWithParams("/Reservation/GetAvailableStations", params).then(function (data) {
                if (data.Data) {
                    $scope._availableStationList = [];
                    var filterStationList = data.Data;
                    for (var i = 0; i < filterStationList.length; i++) {
                        if (input.StationIds.indexOf(filterStationList[i].StationId) < 0) {
                            filterStationList[i].IsSelected = false;
                            $scope._availableStationList.push(filterStationList[i]);
                        }
                    }
                }
            });
            $scope._selectAllMultipleStation = false;
            $(".ams-checkbox").prop("checked", false);
            $(".ams-checkbox-all").prop("checked", false);
        }

        var callbackFn, args;
        
        $scope._addSelectedStations = function () {
            var selectedStation = [];
            for (var i = 0; i < $scope._availableStationList.length; i++)
            {
                if ($scope._availableStationList[i].IsSelected) {
                    $scope._availableStationList[i].LocationId = args.LocationId;
                    $scope._availableStationList[i].StartDate = args.StartDate;
                    $scope._availableStationList[i].EndDate = args.EndDate;
                    selectedStation.push($scope._availableStationList[i]);
                }
            }

            global.slideModalShow('#AddMultipleStationSelectCtrl', '.page-header', 'S');
            callbackFn(selectedStation);
        }

        $scope._onChangeAllMultipleStationChkbox = function (isTicked) {
            if (isTicked) {
                for (var i = 0; i < $scope._availableStationList.length; i++) {
                    $scope._availableStationList[i].IsSelected = true;
                    $(".ams-checkbox").prop("checked", true);
                }
            }
            else {
                for (var i = 0; i < $scope._availableStationList.length; i++) {
                    $scope._availableStationList[i].IsSelected = false;
                    $(".ams-checkbox").prop("checked", false);
                }
            }
        }

        $scope.$on("openAddMultipleStationSelectSlider", function (e, params, callback) {
            args = params;
            callbackFn = callback;
            getAvailableStationList(params)
            global.slideModalShow('#AddMultipleStationSelectCtrl', '.page-header', 'S');
        });

        $scope.addMultipleStationSelectSliderCloseBtn = function () {
            global.slideModalShow('#AddMultipleStationSelectCtrl', '.page-header', 'S');
            $('#AddMultipleStationSelectCtrl.popupSlide').removeAttr('size');
        };

        $scope.addMultipleStationSelectSliderCompExp = function () {
            global.slideModalMinMax('#AddMultipleStationSelectCtrl', '.page-header');
        };

        }]);

    module.controller('EditSelectedStationCtrl', ['$scope', 'API', 'localStorageService',
        function ($scope, API, localStorageService) {

            var _orgId = localStorageService.getOrgId();
            $scope._availableStationList = [];
            $scope._editStation = {};

            var callbackFn, args;

            $scope._editSelectedStations = function () {
                //station.LocationId = args.LocationId;
                callbackFn($scope._editStation);
            }
            
            $scope.$on("openEditSelectedStationSlider", function (e, params, callback) {
                //console.log(params);
                args = params;
                $scope._editStation = {};
                angular.copy(params, $scope._editStation);
                $scope._editStation.rvDate = moment.utc($scope._editStation.StartDate).format("MM/DD/YYYY");
                $scope._editStation.rvStartTime = moment.utc($scope._editStation.StartDate).format("hh:mm A");
                $scope._editStation.rvEndTime = moment.utc($scope._editStation.EndDate).format("hh:mm A");

                callbackFn = callback;
                $scope._availableStationList = $scope._stationResource;
                global.slideModalShow('#EditSelectedStationSlider', '.page-header', 'S');
            });

            $scope.editSelectedStationSliderCloseBtn = function () {
                global.slideModalShow('#EditSelectedStationSlider', '.page-header', 'S');
                $('#EditSelectedStationSlider.popupSlide').removeAttr('size');
            };

            $scope.editSelectedStationSliderCompExp = function () {
                global.slideModalMinMax('#EditSelectedStationSlider', '.page-header');
            };

        }]);


})(angular.module('AdminCoachModuleSPA'));