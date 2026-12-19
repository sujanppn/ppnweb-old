

(function (module) {

	var timezoneOffset = new Date().getTimezoneOffset() * (-1);
	userTimezone = timezoneOffset.toString();
	var searchCount = 0;
	var editEventBySearchEventTitle = false;

	module.controller('CalendarCtrl', ['$scope', 'API', 'dialogService', '$location', '$window', 'SchedulerService', 'ServicesForEventList', '$timeout', 'alertService',
		'localStorageService', '$routeParams',
		function ($scope, API, dialogService, $location, $window, SchedulerService, ServicesForEventList, $timeout, alertService, localStorageService, $routeParams) {
			$window.document.title = "Calendar";

			var _orgId = localStorageService.getOrgId();
			$scope.isOrgAdmin = localStorageService.isOrgAdmin(_orgId);

			$scope.dummyOrgLogoURL = '/Content/assets/images/ppn/logo-invert.png';
			$scope.dummyOrgLogoURLForReadOnly = '/Content/images/dummy-org-img.jpg';
			$scope._orgLogo = apiBaseURL + localStorage['_OrgLogo'];
			$scope.filteredEventList = [];
			$scope.checkedAll = {};
			var _sportsID = 0;
			$scope._sportsName = '';
			if (localStorage._UserType === 'Coach') {
				$scope.isCoach = true;
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = localStorage._OrgSportsId;
					$scope._sportsName = localStorage._OrgSportsName;
				}
			}

			//  $scope.programTypeArray = [];
			var isMobNTab = window.global.isTabOrMobile;

			if (isMobNTab) {
				$scope.isTabNMob = true;
			}
			else {
				$scope.isTabNMob = false;
			}
			var getEeventType = function () {
				API.get("/EventType/GetEventTypes").then(function (result) {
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

			$scope.isCopyEvent = false;
			//getEeventType();
			$scope.isProgramExecuteEnabled = false;
			$scope.isTryoutEvent = false;
			var allPlayerId = _orgId + ":" + "Organization";
			var endDateWithOneHourAdd;
			var editEventDetails = {};
			$scope.searchTextAutoCompModel = {};

			$scope.searchTextAutoCompModel.text = '';

			//Location $scopes used in schedular dropdown
			$scope.location = {};
			$scope.location.ItemLocations = [];
			//end Location $scope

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

			$('.k-button.k-primary.k-scheduler-update').attr('disabled', true);;

			$scope.options = {
				format: "#",
			};

			$scope.importanceLevelVal = null;
			$scope._filterParamObj = {
				filterBypersonal: null,
				filterBySingupRequired: null,
				filterByPaid: null,
				eventStatusId: null,
				eventTypeId: null,
				seasonTeamId: null,
				seasonTeamIds: [],
				filterBySignedupEventOnly: null,
				isCoachView: false,
				CoachIds: [],
				eventCoachOnlyFlag: false,
				selectAllCoaches: false
			};

			$scope.isReadDataSource = false;
			var recurrenceRuleAdd = null;
			var unSubscribeFlage = false;
			var filterByCondition = {
				arrayView: [
					{ type: "day" },
					{ type: "week" },
					{ type: "month", selected: true },
					{ type: SchedulerService.customAgendaMonthlyView(), title: "agenda" }
				],
				eventFilter: true,
				defaultEventtypeVal: 0,
				moduleName: "Scheduler"
			};

			if ($scope.isOrgAdmin) {
				filterByCondition.arrayView.push({
					type: SchedulerService.customCoachDayView(),
					title: "coach",
					group: {
						resources: ["Coaches"]
					}
				});
			}
			$scope.currentViewSelected = false;
			$scope.savedViewName = JSON.parse(localStorage._Roles)["DefaultCalendarView"];// localStorage._Roles.DefaultCalendarView;
			if ($scope.savedViewName) {
				//            if ($scope.savedViewName != 'month') {

				//                if (filterByCondition.arrayView.find(v => v.type == $scope.savedViewName|| v.title == $scope.savedViewName)) {
				//                    filterByCondition.arrayView.find(v => v.type == 'month').selected = false;
				//                    filterByCondition.arrayView.find(v => v.type == $scope.savedViewName || v.title == $scope.savedViewName).selected = true;
				//                }

				//}
				if ($scope.savedViewName != 'month') {
					if (filterByCondition.arrayView.find(function (v) {
						return v.type == $scope.savedViewName || v.title == $scope.savedViewName;
					})) {
						filterByCondition.arrayView.find(function (v) {
							return v.type == 'month';
						}).selected = false;
						filterByCondition.arrayView.find(function (v) {
							return v.type == $scope.savedViewName || v.title == $scope.savedViewName;
						}).selected = true;
					}
				}
				$scope.currentViewSelected = true;
			}

			$scope.filterEventsByCoach = function () {
				var scheduler = $("#scheduler").data("kendoScheduler");
				$.when($scope.scheduler.resources[0].dataSource.read()).done(function () {
					$scope.scheduler.view(scheduler.viewName());
				});

				setTimeout(function () {
					$('.k-slot-cell, .k-today, .k-today.k-nonwork-hour').css({ 'width': '243px' });
					var requireCalenderWidth = $('#scheduler > div.k-floatwrap.k-header.k-scheduler-toolbar').width() - $('#scheduler > table > tbody > tr:nth-child(1) > td:nth-child(1) > div > table').width();
					$('#scheduler > table > tbody > tr:nth-child(2) > td:nth-child(2) > div').width(requireCalenderWidth);
					$('#scheduler > table > tbody > tr:nth-child(1) > td:nth-child(2) > div > div').width(requireCalenderWidth - 17);
				}, 500);

			};


			//coach view
			$scope.selectAllCoaches = function (isChecked) {
				if (isChecked) {
					$scope._filterParamObj.CoachIds = [];
					for (var i = 0; i < $scope.coachResource.length; i++) {
						$scope._filterParamObj.CoachIds.push($scope.coachResource[i].CoachId);
					}
				}
				else {
					$scope._filterParamObj.CoachIds = [];
				}
			}

			$scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();

			$scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);

			//$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

			$scope.coachDataSource = SchedulerService.getCoachDataSource($scope);

			$scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);

			$scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

			$scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'Scheduler');

			//$scope.ageLevelDataSource = SchedulerService.getAgeLevelDataSource($scope);

			$scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);


			//$scope.allDaySlotFalseMaking = function () {
			//	setTimeout(function () {
			//		$scope.schedulerOptions.allDaySlot=false;
			//	}, 8000);
			//}; $scope.allDaySlotFalseMaking();

			SchedulerService.getGradYearLookup($scope);

			//SchedulerService.getSurveyList($scope);

			// Get all the required lookups for coach - new design pattern
			SchedulerService.getLookupsForCoach($scope);

			//Copy event - clone
			//$scope.cloneEvent = function (evt) {
			//    alert('copy event');
			//    $scope.isCopyEvent = true;
			//    SchedulerService.cloneEvent(evt, $scope);
			//};

			$scope.showHideEventType = true;

			
			//sEventNote
			$scope.addEventNotes = function (eventMetaId) {
				$scope.EventNoteLits = [];
				if (eventMetaId != 0 && eventMetaId != null) {
					$scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
				}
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

			$scope.addRepeat = function () {
				$("#addRepeatModel").modal('show');
			};
			//$scope.showHideProgramType = false;

			//$scope.addProgramTypeCode = function (eventTypeId) {
			//    if (eventTypeId != null && $scope.eventTypeDataSource1) {
			//        var lookUpName = global.getMatchedPropertyByProperty($scope.eventTypeDataSource1, "EventTypeId", eventTypeId, "LookUpName");

			//        $scope.showHideProgramType = false;
			//        $scope.tournamentFlag = false;

			//        if (lookUpName === "program") {
			//            $scope.showHideProgramType = true;
			//        }else{
			//            $scope.programTemplateId = '';

			//        }
			//        if (lookUpName === "tournament") {
			//            $scope.tournamentFlag = true;
			//        } 
			//    }

			//}

			$scope.updateDefaultView = function () {

				if (!$scope.currentViewSelected)
					return;
				var model = {
					ActionFor: 'C',
					DefaultCalendarView: $scope.selectedViewName
				};
				var config = {
					ShowSuccessMessage: false
				};
				API.post("/Settings/UserDefaultSettingUpdate", model, config).then(function (data) {
					var rolesObj = JSON.parse(localStorage._Roles);
					rolesObj["DefaultCalendarView"] = $scope.selectedViewName;
					localStorage._Roles = JSON.stringify(rolesObj);
					$scope.savedViewName = $scope.selectedViewName;
					//JSON.parse(localStorage._Roles)["DefaultCalendarView"] = $scope.selectedViewName;
				});

			};
			$scope.selectedViewUpdate = function () {
				var scheduler = $("#scheduler").data("kendoScheduler");
				$scope.selectedViewName = scheduler.viewName().toString();
				if ($scope.savedViewName == $scope.selectedViewName) {
					$scope.currentViewSelected = true;
				}
				else {
					$scope.currentViewSelected = false;
				}

			};

			$scope.getfilterListName = [];

			//if (searchCount != 0) {
			var getDataSource = function () {
				$scope.scheduler.dataSource.read();
			};




			$scope.$watch(
				function ($scope) {

					return $scope._filterParamObj.filterBypersonal;
				},
				function (newValue) {

					if (newValue) {

						$scope.getfilterListName.push({ Value: 'Personal Event', filterType: 'PerSonalEvent', color: null });
						filterByPersonalEvent = true;
						// $scope.scheduler.dataSource.read();
						getDataSource();
					}
					else {
						$scope._filterParamObj.filterBypersonal = null;
						var index = global.getMatchedIndexByObject($scope.getfilterListName, 'Value', 'Personal Event')
						if (index >= 0) {
							$scope.getfilterListName.splice(index, 1);
							//$scope.scheduler.dataSource.read();
							getDataSource();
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
						// $scope.scheduler.dataSource.read();
						getDataSource();
					}
					else {
						$scope._filterParamObj.filterBySingupRequired = null;
						var index = global.getMatchedIndexByObject($scope.getfilterListName, 'Value', 'SignUp Required');
						if (index >= 0) {
							$scope.getfilterListName.splice(index, 1);
							// $scope.scheduler.dataSource.read();
							getDataSource();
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
						getDataSource();
						//$scope.scheduler.dataSource.read();
					}

					else {
						$scope._filterParamObj.filterByPaid = null;
						var index = global.getMatchedIndexByObject($scope.getfilterListName, 'Value', 'Paid')
						if (index >= 0) {
							$scope.getfilterListName.splice(index, 1);
							//$scope.scheduler.dataSource.read();
							getDataSource();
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
							var getValueByEventId = getMatchedValueById($scope.eventStatusDataSource1, "EventStatusName", "EventStatusId", newValue)
							//var getValueByEventId = global.getMatchedPropertyByProperty($scope.eventStatusDataSource._pristineData, "EventStatusId", newValue, "EventStatusName");
							$scope.getfilterListName.unshift({ Value: 'Event Status:' + getValueByEventId, EventStatusId: newValue, filterType: 'EventStatus', color: null });
							//$scope.scheduler.dataSource.read();
							getDataSource();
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
						//$scope.scheduler.dataSource.read();
						getDataSource();
					}
				}
			);

			//sFilter by SeasonTeamId
			//$scope.$watch(
			//   function ($scope) {
			//       return $scope._filterParamObj.seasonTeamId;
			//   },
			//   function (newValue, oldValue) {
			//       //if (newValue) {
			//       //    var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', 'SeasonTeam')
			//       //    if (index >= 0) {
			//       //        $scope.getfilterListName.splice(index, 1);
			//       //    }
			//       //    var getValueByEventId = getMatchedValueById($scope.TeamDataSource1, "SeasonTeamName", "SeasonTeamId", newValue);
			//       //    //var getValueByEventId = global.getMatchedPropertyByProperty($scope.TeamDataSource._pristineData, "SeasonTeamId", newValue, "SeasonTeamName");

			//       //    $scope.getfilterListName.unshift({ Value: 'Teams:' + getValueByEventId, SeasonTeamId: newValue, filterType: "SeasonTeam", color: null });
			//       //    //$scope.scheduler.dataSource.read();
			//       //    getDataSource();
			//       //}
			//   }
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
						var index = global.getMatchedIndexByObject($scope.getfilterListName, 'filterType', 'SignedupEventOnly');

						if (index >= 0) {
							$scope.getfilterListName.splice(index, 1);
							getDataSource();
						}
					}
				}
			);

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
			}

			$scope.removeFilterList = function (item) {

				if (item.filterType === "PerSonalEvent") {
					$scope._filterParamObj.filterBypersonal = null;
				}
				else if (item.filterType === "SingupREquired") {
					$scope._filterParamObj.filterBySingupRequired = null;
				}
				else if (item.filterType === "Paid") {
					$scope._filterParamObj.filterByPaid = null;
				}
				else if (item.filterType === "EventStatus") {
					$scope._filterParamObj.eventStatusId = null;
				}
				else if (item.filterType === "EventType") {
					$scope._filterParamObj.eventTypeId = null;
				}
				else if (item.filterType === "SeasonTeam") {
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
				else if (item.filterType === "SignedupEventOnly") {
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

			//sSigup attendance and view attendanc list

			$scope.ExportExcelSelect = false;


			$scope._signUpRequired = {
				EventMetaId: '',
				SignedUp: null,
				AttendingFlag: null
			};

			// Print the Event List -- Santosh Thapa 
			$scope.printEventListTable = function () {
				$scope.filteredEventList = ServicesForEventList.getData();
				$scope.ExportExcelSelect = false;


				if ($scope.filteredEventList && $scope.filteredEventList.length > 0) {
					setTimeout(function () {
						PrintDiv();
					}, 300);
				} else {
					alert("Event Not Found");
					return;
				}
			};

			function PrintDiv() {
				var divToPrint = document.getElementById('printEventList');
				var popupWin = window.open('', '_blank');
				popupWin.document.open();
				popupWin.document.write('<html> <head><style>table{font-family: Roboto, "Helvetica Neue", Helvetica, Arial, sans-serif;}table, th, td {border: 1px solid #e3e3e3;border-collapse: collapse;color: #4a4a4a;}th, td {padding: 5px;}th {text-align: left;} .activity-log-footer {position: absolute;bottom: 0; width: 100%;visibility:hidden;}table tr:nth-child(even){background:#f7f7f7;}</style></head><body onload="window.print()"> ' + divToPrint.innerHTML + '   </html>');
				popupWin.document.close();
			}

			$scope.exportExcelEventListTable = function () {
				$scope.filteredEventList = ServicesForEventList.getData();
				$scope.ExportExcelSelect = true;
				if ($scope.filteredEventList && $scope.filteredEventList.length > 0) {
					setTimeout(function () {
						fnExcelReport();
					}, 300);
				} else {
					alert("Event Not Found");
					return;
				}
			};


			function fnExcelReport() {
				var tab_text = '<table class="table table-striped" border="1px" style="font-size:15px" ">';
				var textRange;
				var j = 0;
				var tab = document.getElementById('EventListTable'); // id of table
				var copyTab = tab;
				var lines = copyTab.rows.length;
				// the first headline of the table
				if (lines > 0) {
					tab_text = tab_text + '<tr>' + tab.rows[0].innerHTML + '</tr>';
				}
				// table data lines, loop starting from 1
				for (j = 1; j < lines; j++) {
					tab_text = tab_text + "<tr>" + tab.rows[j].innerHTML + "</tr>";
				}
				tab_text = tab_text + "</table>";
				tab_text = tab_text.replace(/<A[^>]*>|<\/A>/g, "");             //remove if u want links in your table
				tab_text = tab_text.replace(/<img[^>]*>/gi, "");                 // remove if u want images in your table
				tab_text = tab_text.replace(/<input[^>]*>|<\/input>/gi, "");    // reomves input params

				var ua = window.navigator.userAgent;
				var msie = ua.indexOf("MSIE ");

				// if Internet Explorer
				if (msie > 0 || !!navigator.userAgent.match(/Trident.*rv\:11\./)) {
					txtArea1.document.open("txt/html", "replace");
					txtArea1.document.write(tab_text);
					txtArea1.document.close();
					txtArea1.focus();
					sa = txtArea1.document.execCommand("SaveAs", true, "DataTableExport.xls");
				}
				else // other browser not tested on IE 11{
					var uri = 'data:application/vnd.ms-excel,' + encodeURIComponent(tab_text);
				var downloadLink = document.createElement("a");
				downloadLink.href = uri;
				downloadLink.download = $scope.filteredEventList[0].OrganizationName + "_Events" + ".xls";
				document.body.appendChild(downloadLink);
				downloadLink.click();
				document.body.removeChild(downloadLink);
			}


			$scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';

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

			//$scope.showWhoAreSigning = function () {
			//    SchedulerService.getWhoAreSigningList($scope);
			//    SchedulerService.getInviteeListByStatus($scope);

			//    //get the maxm z-index of the respective div or elm
			//    var index = parseInt(global.findHighestZIndex('.popupSlide'));
			//    $('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
			//    $('.modal-content.second-popup').css({ 'z-index': index + 3 });
			//};

			$scope.filterInvities = false;
			$scope.filterWaitingList = false;
			$scope.filterInterestedList = false;

			$scope.showWhoAreAttending = function (isAllInvities, filterWaitingList, filterInterestedList) {

				$timeout(function () {
					$scope.checkedAll.isChecked = false;
					$("#checkedAllId").prop('checked', false);
					$scope.$apply();
				}, 500);

				//SchedulerService.getWhoAreAttending($scope, isAllInvities);
				SchedulerService.getWhoAreAttendingNew($scope, isAllInvities, filterWaitingList, filterInterestedList);

				//get the maxm z-index of the respective div or elm
				var index = parseInt(global.findHighestZIndex('.popupSlide'));
				$('.modal.second-popup-wrap').css({ 'z-index': index + 2 });
				$('.modal-content.second-popup').css({ 'z-index': index + 3 });
			};

			$scope.close = function () {
				$scope.filterWaitingList = false;
				$scope.filterInterestedList = false;
				$('#showWaitingListFlag').prop('checked', false);
				$('#showInterestedListFlag').prop('checked', false);
			}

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

			$scope.onAttendanceCheckAllHandle = function (isTrueFalse) {

				if (isTrueFalse) {
					angular.forEach($scope.PlayerAttancceList.EventAttendance, function (item, key) {
						if (item.EventPaymentStatusLookUp != 'refunded' && item.EventPaymentStatusLookUp != 'partiallyrefunded') {
							item.AttendanceFlag = true;
							// checkbox{{$index+1}}
							$("#checkbox" + (key + 1)).prop('checked', true);
						}
					});
				}
				else {
					angular.forEach($scope.PlayerAttancceList.EventAttendance, function (item, key) {
						if (item.EventPaymentStatusLookUp != 'refunded' && item.EventPaymentStatusLookUp != 'partiallyrefunded') {
							item.AttendanceFlag = false;
							$("#checkbox" + (key + 1)).prop('checked', false);
						}
					});
				}
			}

			$scope.tackAttendance = function (eventMetaId) {
				SchedulerService.tackAttendance($scope, eventMetaId);
			};

			$scope._checkAllDayFlage = function (sDate, eDate) {
				$("#start").val(moment(sDate).format('MM/DD/YYYY h:mm A'));
				$("#start").trigger('change');
				// alert($("#start").val())
				$("#enddate").val(moment(eDate).format('MM/DD/YYYY h:mm A'));
				$("#enddate").trigger('change');
			}
			//sEnd Take Attendance
			$scope.onCreateIndividualEventChange = function (val) {
				SchedulerService.onCreateIndividualEventChange($scope, val);
			};
			$scope.handleCreateIndividualCheckbox = function (val, isCopy) {
				SchedulerService.handleCreateIndividualCheckbox($scope, val, isCopy);
			};
			//end sSign up attendance and view attendance list

			//scheduler Event search by different paramiters
			$('#serchResult').hide();
			$('#bakcToscheduler').hide();
			$scope.EventTitleList = [];
			$scope.initialScheduler = '';

			$scope.queryPram = {
				//eventTypeName: '',
			};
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

			$('#radiocb').click(function (e) {


			});

			$scope.checkImportanceLevel = function (e) {

				var val = '';
				var e = e || null;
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
			$scope.highImportance = function (highImportance) {
				//   alert(highImportance);
				if (highImportance) {
					$("#highImportance").parent().addClass("isPrivate");
					$("#highImportance").parent().removeClass("isPublic");
				}
				else {
					$("#highImportance").val(false);
					$("#highImportance").parent().removeClass("isPrivate");
					$("#highImportance").parent().addClass("isPublic");

				}
			};

			$scope.publicEvent = function () {
				$("#organizationEvent").data("kendoMobileSwitch").enable(true);
				$("#teamEventId").data("kendoMobileSwitch").enable(true);
				$("#allPlayerInvitees").data("kendoMobileSwitch").enable(true);
			};

			$scope.gotoGameRoster = function (id, rId, seasonTeamId, teamRosterStatus) {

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
					//alert('Team roster is not approved yet! Please approve it first.');
					var seasonTeamName = "";
					if ($scope.TeamDataSource1) {
						seasonTeamName = global.getMatchedPropertyByProperty($scope.TeamDataSource1, "SeasonTeamId", seasonTeamId, "SeasonTeamName");
					}
					alertService.showDialog("Warning", "Team roster for <b>" + seasonTeamName + "</b> has not been approved or finalized. Team roster/players must be approved to setup a game roster.");
					return;
				}
				else {
					var sportsTemplateName = '';
					if ($scope._sportsName === 'soccer' || $scope._sportsName === 'hockey' || $scope._sportsName === 'softball') {
						sportsTemplateName = $scope._sportsName;
					}

					//set params to return to calendar from gameroster
					localStorage._grStartDate = moment.utc($scope._eventDetail.StartDate, "YYYY-MM-DDThh:mm:00.000Z").format("MM/DD/YYYY");

					var redirect = '/gameroster' + sportsTemplateName + '?eid=' + id + '&sid=' + seasonTeamId + "&ReturnUrl=coachcalendar";
					$location.url(redirect);
				}
			};

			//get Script fucntion
			SchedulerService.getScriptFunction();

			SchedulerService.commonServices($scope);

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
					}, 0);

				}
				else {
					$('.multiSelectExpand').css({ 'display': 'none' });
				}
			};

			// Program execute
			$scope.executeProgram = function (eventMetaId, programTemplateId) {
				if (programTemplateId) {
					$('#radOnlyEvent').modal('hide');
					// Show all invitees if no sign up is required
					var showAllInvitees = $scope._eventDetail.IsSignUpRequired === true ? false : true;
					$scope.$broadcast('eventIdForProgramExecute', eventMetaId, showAllInvitees);
				}
				else {
					alert("Program template is not linked with this event.");
				}
			};

			var expandState = false;

			$("#calendarSliderbtn").click(function (e) {
				global.slideModalShow('#calendarSlider', '.page-header');
			});

			$("#calendarSliderCloseBtn").click(function (e) {
				global.slideModalShow('#calendarSlider', '.page-header');
			});

			$('#calendarSliderCompExp').click(function () {
				global.slideModalMinMax('#calendarSlider', '.page-header');
			});



			////add Invitees List by Template
			var clearFunction = function () {
				$scope.inviteeFilter = {
					Name: '',
					Type: '',
					GradYears: [],
					AgeGroupIds: [],//($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
					CurrentSeasonOnly: true,
					DobStart: '',
					DobEnd: ''
				};
				$('#graduationYearId').val('');
				$('#playerAndTeamNameId').val('');
				$('#chk_pAll').prop('checked', false);
				$('#chk_pAll').removeAttr('checked');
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
						if (!global.getMatchedCountByProperty($scope.invitessListPush, 'ID', $scope.inviteestPlayerList[i].ID)) {
							$scope.invitessListPush.push({ ID: $scope.inviteestPlayerList[i].ID, Name: $scope.inviteestPlayerList[i].Name, index: $scope.inviteestPlayerList[i].ID.split(":").join(''), UserId: $scope.inviteestPlayerList[i].UserId });
							$('#invitees' + $scope.inviteestPlayerList[i].ID.split(":").join('')).prop('checked', true);
						}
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
					$scope.invitessListPush.push({ ID: item.ID, Name: item.Name, index: checkBoxid, UserId: item.UserId });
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
				//$scope.invitessListPush = [];
				angular.copy($scope.orginalInviteesNameList, $scope.invitessListPush);
				var configs = {
					'z-index': '10080'
				};
				global.slideModalShow('#inviteesSetting', '.page-header', 'L', configs);
			};

			$scope.inviteesSettingCompExp = function () {
				global.slideModalMinMax('#inviteesSetting', '.page-header', 'L', { 'z-index': '10080' });
			};

			//event image uploader
			SchedulerService.eventImageForCoach($scope);


			//Add Template filter by age group and Program type
			$scope.AgeGroupId = 0;
			$scope.ProgramTypeCode = 0;
			$scope.txtProgramTemplateSearch = '';
			$scope.programTemplateId = '';
			var countAddFunction = 0;
			$scope.addTemplate = function () {
				$scope.AgeGroupId = 0;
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
					$("#PBTemplateGrid").data("kendoGrid").dataSource.page(1);
				}

				var configs = {
					'z-index': '10080'
				};
				global.slideModalShow('#templateSetting', '.page-header', 'L', configs);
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
					$("#PBTemplateGrid").data("kendoGrid").dataSource.page(1);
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
				global.slideModalShow('#templateSetting', '.page-header', 'L', configs);
			};
			$(document).on('click', '#templateSettingCompExp', function () {
				var configs = {
					'z-index': '10008'
				};
				$timeout(function () {
					global.slideModalMinMax('#templateSetting', '.page-header', 'L', configs);
				}, 100);
			});
			global.sliderResize();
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
				};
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
					};
					evtPaySlider();
				}
				else {
					$scope.payAndSignUpSingle(autoSignUpForEvent);
				}

			};

			//Reservations
			$scope._selectedReservation = null;
			var callbackFnMyReservation = function (reservationObj) {
				if (reservationObj.Remove === true) {
					$scope._selectedReservation = null;
				}
				else {
					$scope._selectedReservation = reservationObj;
				}
			}
			$scope.openMyReservationSlider = function (locationId, reservationId, eventMetaId) {

				var location = "";
				try {
					location = global.getMatchedPropertyByProperty($scope._eventLocationLookup, 'LocationId', locationId, 'DisplayName');
				} catch (e) {
					console.log(e);
				}

				var inputObj = {
					LocationId: locationId,
					Location: location,
					ReservationId: reservationId,
					EventMetaId: eventMetaId
				};

				$scope.$broadcast("openMyReservationSlider", inputObj, callbackFnMyReservation);
			}


			//Chat Slider
			$scope.evtChat = {};

			var initEventChat = function () {
				$scope.evtChat = {
					ChatId: "",
					Message: "",
					GroupName: ""
				};
			}

			var createNewChatGroup = function (eventMetaId, groupName) {
				if (!eventMetaId) {
					return;
				}

				var model = {
					ChatId: 0,
					GroupName: groupName,
					EventMetaId: eventMetaId
				};
				var config = {
					ShowSuccessMessage: false
				};
				API.post("/Chat/ChatGroupCreate", model, config).then(function (data) {
					if (data.Data) {
						$scope.evtChat.ChatId = data.Data.ChatId;
						$scope.evtChat.GroupName = groupName;
						global.slideModalShow('#eventChatSlider', '.page-header', 'S');
					}
				});
			}

			var getChatDetailByGroupId = function (eventMetaId, groupName) {
				API.get("/Chat/GetChatDetailByGroupId?groupId=" + eventMetaId + "&groupType=E").then(function (data) {
					if (data.Data) {
						$scope.evtChat.ChatId = data.Data.ChatId;
						$scope.evtChat.GroupName = data.Data.GroupName;
						global.slideModalShow('#eventChatSlider', '.page-header', 'S');
					}
					else {
						createNewChatGroup(eventMetaId, groupName);
					}
				});
			}

			$scope.openChatSlider = function (eventMetaId, eventTitle) {
				initEventChat();
				//get chatId or create event chat group
				getChatDetailByGroupId(eventMetaId, eventTitle);
			}

			$scope.sendChatMessage = function () {
				var msg = {
					ChatId: $scope.evtChat.ChatId,
					ChatMemberUserId: 0,
					Message: $scope.evtChat.Message,
					MessageType: "G"
				};
				var config = { DefaultSuccessMessage: "Message sent successfully.", LoaderText: "Sending.." };
				API.post("/Chat/ChatUpdate", msg, config).then(function (data) {
					// update view
					initEventChat();
					global.slideModalShow('#eventChatSlider', '.page-header', 'S');
				});
			}

		}]);

})(angular.module('AdminCoachModuleSPA'));