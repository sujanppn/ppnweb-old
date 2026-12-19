

(function (module) {

	module.controller('MyTeamCtrl', ['$scope', 'API', '$compile', '$window', '$rootScope', 'SchedulerService', 'ServicesForEventList', '$location', '$timeout', 'lookup_SeasonTeam',
		function ($scope, API, $compile, $window, $rootScope, SchedulerService, ServicesForEventList, $location, $timeout, lookup_SeasonTeam) {

			$timeout(function () {
				$window.document.title = "My Team";
			}, 1999);

			$scope._selectedSeasonTeamId = 0;

			var dummyImage = baseURL + '/Content/images/dummy-profile-img.png';
			$scope._teamDetails = {};
			$scope._orgCoaches = [];
			$scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };
			$scope.msz = false;
			$scope.isOrgValid = false;

			var teamList = [];
			$scope.isShowHide = false;
			var _orgId = 0;
			var _orgSeasonId = 0;

			if (localStorage._OrgId) {
				_orgId = localStorage._OrgId;
				$scope.isOrgValid = true;
			}

			if (localStorage._OrgSeasonId) {
				_orgSeasonId = localStorage._OrgSeasonId;
			}

			$scope.checkedAll = {};

			var _sportsID = 0;

			$scope._orgLogo = apiBaseURL + localStorage['_OrgLogo'];

			$scope.TeamAgenda = [];
			$scope.ExportExcelSelect = false;

			$scope.orgId = _orgId;

			$scope._sportsName = "";
			if (localStorage._UserType == 'Coach') {
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = parseInt(localStorage._OrgSportsId);
					$scope._sportsName = localStorage._OrgSportsName;
				}
			}
			else if (localStorage._UserType == 'Player') {
				if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
					_sportsID = localStorage._SelectedSportsId;
					$scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
				}
			}

			$scope.CoachList = [];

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

				API.get('/CoachProfile/GetMyTeamDetails/' + $scope._selectedSeasonTeamId).then(function (data) {

					$scope._teamDetails = data.Data;


					$scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };

					angular.forEach(data.Data["CoachList"], function (obj, key) {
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

					$scope.CoachList = data.Data["CoachList"];

					angular.forEach($scope._teamDetails.TeamPlayers, function (item, key) {

						if (item.UserProfileImage != null && item.UserProfileImage != '') {

							item.UserProfileImage = item.UserProfileImage + '?d=' + new Date();
						}
					});
				});
			};

			$scope.callFromChildFun = function () {
				getTeamDetails();
			};

			$scope.onSeasonTeamChange = function () {
				if ($scope._selectedSeasonTeamId !== 0 && $scope._selectedSeasonTeamId !== null) {
					$scope._filterParamObj.seasonTeamId = $scope._selectedSeasonTeamId;
					getTeamDetails();
					try {
						$scope.scheduler.dataSource.read();
					} catch (e) {
						//console.log(e);
					}
				}
			};

			$scope.isShowMyTeamAgenda = false;
			$scope.selectedTeam_kOptions = {
				dataSource: {
					transport: {
						read: function (e) {
							if (_orgId === undefined) {
								$scope.isOrgValid = false;
								e.success([]);
							}
							else {
								var data = lookup_SeasonTeam.data;
								//console.log(JSON.stringify(data));
								//API.get('/CoachProfile/GetMyTeams/' + _orgId + '/' + _orgSeasonId, { ShowLoader: true }).then(function (data) {

								if (data.Data !== undefined && data.Data !== null) {
									$scope._filterParamObj.seasonTeamId = (data.Data.length > 0) ? data.Data[0].SeasonTeamId : '';
									teamList = data.Data;
									if (data.Data.length === 0) {
										$scope.isOrgValid = false;
										$scope.isShowHide = false;
										$scope.msz = true;
									}
									else {
										$scope.isOrgValid = true;
										$scope.isShowHide = true;
										$scope.msz = false;
									}
									e.success(data.Data);
								}
								else {
									$scope.isOrgValid = false;
									$scope.isShowHide = false;
									$scope.msz = true;
								}
								//});
							}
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
						var template = '<img class="img-thumbnail selected-value" src="' + img + '" alt="" /><span>{{dataItem.SeasonTeamName}}</span>';
						return template;
					}
				},
				template: function (dataItem) {
					var template = '';
					var img = (dataItem.RosterPhoto !== '') ? dataItem.RosterPhoto : dummyImage;
					template = '<div class="tracker-select my-team-ko-wrapper clearfix"><span class="k-state-default tracker-tauko my-team-ko-tauko">' +
						'<img class="img-thumbnail" src="' + img + '" alt="" /></span>' +
						'<span class="k-state-default tracker-jiu"><h3>{{dataItem.SeasonTeamName}}</h3></span></div>';
					return template;
				}
			};

			$scope._filterParamObj = {
				seasonTeamId: null,
			};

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
				moduleName: "CoachMyTeam",

			};
			$scope._signUpRequired = {
				EventMetaId: '',
				SignedUp: null,
				AttendingFlag: null
			};

			//Location $scopes used in schedular dropdown
			$scope.location = {};
			$scope.location.ItemLocations = [];
			//end Location $scope

			$scope.showHideEventType = true;

			$scope.TimeZoneLookUpList = SchedulerService.getTimeZoneLookUpList();

			$scope.TeamDataSource = SchedulerService.getTeamDataSource($scope);

			//$scope.attendees_kOptions = SchedulerService.getAttendeesDataSource();

			$scope.coachDataSource = SchedulerService.getCoachDataSource();

			$scope.eventTypeDataSource = SchedulerService.getEventTypeDateSource($scope);

			$scope.eventStatusDataSource = SchedulerService.getEventStatusDataSource($scope);

			$scope.programTypeDataSource = SchedulerService.getProgramTypeDataSource($scope, 'MyTeam');

			$scope.ageLevelDataSource = SchedulerService.getAgeLevelDataSource($scope);

			$scope.schedulerOptions = SchedulerService.getSchedulerOptions($scope, filterByCondition);

			// Get all the required lookups for coach - new design pattern
			SchedulerService.getLookupsForCoach($scope);

			//event image uploader
			SchedulerService.eventImageForCoach($scope);

			SchedulerService.getScriptFunction();

			SchedulerService.commonServices($scope);

			//add scheduler sections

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
			}

			// Team Agenda Print
			$scope.printTeamAgendaTable = function () {
				$scope.TeamAgenda = ServicesForEventList.getData();
				
				$scope.ExportExcelSelect = false;
				if ($scope.TeamAgenda && $scope.TeamAgenda.length > 0) {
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



			$scope.exportExcelTeamAgendaTable = function () {
				$scope.TeamAgenda = ServicesForEventList.getData();
				$scope.ExportExcelSelect = true;

				if ($scope.TeamAgenda && $scope.TeamAgenda.length > 0) {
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
				downloadLink.download = $scope.TeamAgenda[0].OrganizationName + "_Events" + ".xls";
				document.body.appendChild(downloadLink);
				downloadLink.click();
				document.body.removeChild(downloadLink);
			}

			//sEventNote
			$scope.addEventNotes = function (eventMetaId) {
				$scope.EventNoteLits = [];
				$scope.EventNoteLits = SchedulerService.getEventListDataSource(eventMetaId);
				$("#eventNotes").modal('show');
			};

			$scope.saveEventNote = function () {
				$("#eventNotes").modal('hide');
			};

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
					alert('Team roster is not aprroved yet! Please approve it first.');
				}
				else {
					var redirect = '/gameroster?eid=' + id + '&sid=' + seasonTeamId;
					$location.url(redirect);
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

			$scope.txtProgramTemplateSearch = '';
			var countAddFunction = 0;
			$scope.ProgramTypeCode = 0;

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

			$scope.previewProgram = function (pbTemplateId) {
				$scope.$broadcast('ProgramPreview', { PBTemplateId: pbTemplateId });
			};

			$(document).on('click', '#templateSettingCompExp', function () {
				var configs = {
					'z-index': '10008'
				};
				$timeout(function () {
					global.slideModalMinMax('#templateSetting', '.page-header', 'L', configs);
				}, 100);
			});

			//End Program Template 


			//End Scheduler Function

			$scope._saveMyTeamInfo = function () {

				var jerseyNo = $scope._teamDetails.TeamDetails.JerseyNumber;
				if (jerseyNo === null || jerseyNo === 0) {
					jerseyNo = '';
				}

				var model = {
					SeasonTeamId: $scope._teamDetails.TeamDetails.SeasonTeamId,
					MemberType: 'coach',
					JerseyNumber: jerseyNo
				};
				var isValid = true;
				if (isValid) {
					API.post('/CoachProfile/UpdateMyTeamInfo', JSON.stringify(model)).then(function (data) {
						//console.log(data);
					});
				}
			}
			var expandState = false;


			$scope.PublicProfileCloseBtn = function () {
				global.slideModalShow('#PublicProfile', '.page-header');
				$('#PublicProfile.popupSlide').removeAttr('size');

			}

			$scope.PublicProfileCompExp = function () {
				global.slideModalMinMax('#PublicProfile', '.page-header');

			}

			$scope.mTeamAccor = function () {

				$('.circ-btn i').toggleClass('fa-chevron-circle-down fa-chevron-circle-up');
				$('.mTeam-accor-div').toggleClass('full-detail');
			}

			var pId = 0;
			var sTeamId = 0;
			var jno = 0;

			$scope.changePlayerJerseyNunber = function (playerId, seasionTeamId, jerseyNo, playerName) {
				pId = playerId;
				sTeamId = seasionTeamId;
				jno = jerseyNo;
				$scope.coachJerseyNumber = jerseyNo;
				$scope.PlayerName = playerName;

				if (teamList) {

					$scope.TeamName = global.getMatchedPropertyByProperty(teamList, "SeasonTeamId", $scope._selectedSeasonTeamId, "SeasonTeamName");
				}

				global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');

			};

			$scope._saveJerseyNumber = function () {
				saveJerseyNumber(pId, sTeamId);

			}

			$scope.executeProgram = function (eventMetaId, programTemplateId) {
				if (programTemplateId) {
					$('#radOnlyEvent').modal('hide');
					$scope.$broadcast('eventIdForProgramExecute', eventMetaId);
				}
				else {
					alert("Program template is not linked with this event.");
				}
			};

			var saveJerseyNumber = function (playerId, seasionTeamId) {
				var SeasonTeamJerseyUpdateModel = {};

				SeasonTeamJerseyUpdateModel.PlayerId = playerId;
				SeasonTeamJerseyUpdateModel.SeasonTeamId = seasionTeamId;
				SeasonTeamJerseyUpdateModel.JerseyNumber = $scope.coachJerseyNumber;
				SeasonTeamJerseyUpdateModel.OrganizationId = _orgId;
				API.post('/CoachProfile/SeasonTeamJerseyUpdate', SeasonTeamJerseyUpdateModel, { ShowLoader: true }).then(function (data) {

					for (var i = 0; i < $scope._teamDetails.TeamPlayers.length; i++) {
						if ($scope._teamDetails.TeamPlayers[i].PlayerId === playerId) {
							$scope._teamDetails.TeamPlayers[i].JerseyNumber = $scope.coachJerseyNumber;
							global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
							$('#SetJerseyNumber.popupSlide').removeAttr('size');
						}
					}

				});

			};

			$scope.SetJerseyNumberCloseBtn = function () {
				//slideOn('#performanceCenter', '.page-header');
				global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
				$('#SetJerseyNumber.popupSlide').removeAttr('size');

			};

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


			$scope.SetJerseyNumberCompExp = function () {
				//slideOn('#performanceCenter', '.page-header');
				global.slideModalMinMax('#SetJerseyNumber', '.page-header');
			};

			$scope.expTemplateSettingSlider = function () {
				global.slideModalMinMax('#templateSetting', '.page-header');
			};



			//Injury Report

			$scope.getGameInjuryReportSlider = function () {
				$scope.$broadcast('getGameInjuryReport', { TeamId: $scope._selectedSeasonTeamId })
				global.slideModalShow('#InjuryReportSlider', '.page-header', 'F');
			};

			$scope.InjuryReportSliderCloseBtn = function () {
				global.slideModalShow('#InjuryReportSlider', '.page-header', 'F');
				$('#InjuryReportSlider.popupSlide').removeAttr('size');
			};


			//Chat Slider
			$scope.teamChat = {};

			var initTeamChat = function () {
				$scope.teamChat = {
					ChatId: "",
					Message: "",
					GroupName: ""
				};
			}

			var createNewChatGroup = function (seasonTeamId, groupName) {

				if (!seasonTeamId) {
					return;
				}

				var model = {
					ChatId: 0,
					GroupName: groupName,
					SeasonTeamIds: seasonTeamId ? seasonTeamId.toString() : ""
				};
				var config = {
					ShowSuccessMessage: false
				};
				API.post("/Chat/ChatGroupCreate", model, config).then(function (data) {
					if (data.Data) {
						$scope.teamChat.ChatId = data.Data.ChatId;
						$scope.teamChat.GroupName = groupName;
						global.slideModalShow('#teamChatSlider', '.page-header', 'S');
					}
				});
			}

			var getChatDetailByGroupId = function (seasonTeamId, groupName) {
				API.get("/Chat/GetChatDetailByGroupId?groupId=" + seasonTeamId + "&groupType=T").then(function (data) {
					if (data.Data) {
						$scope.teamChat.ChatId = data.Data.ChatId;
						$scope.teamChat.GroupName = data.Data.GroupName;
						global.slideModalShow('#teamChatSlider', '.page-header', 'S');
					}
					else {
						createNewChatGroup(seasonTeamId, groupName);
					}
				});
			}

			$scope.openChatSlider = function (seasonTeamId, teamName) {
				initTeamChat();
				//get chatId or create event chat group
				getChatDetailByGroupId(seasonTeamId, teamName);
			}

			$scope.sendChatMessage = function () {
				var msg = {
					ChatId: $scope.teamChat.ChatId,
					ChatMemberUserId: 0,
					Message: $scope.teamChat.Message,
					MessageType: "G"
				};
				var config = { DefaultSuccessMessage: "Message sent successfully.", LoaderText: "Sending.." };
				API.post("/Chat/ChatUpdate", msg, config).then(function (data) {
					// update view
					initTeamChat();
					global.slideModalShow('#teamChatSlider', '.page-header', 'S');
				});
			}



			global.sliderResize();
		}]);

})(angular.module('AdminCoachModuleSPA'));
