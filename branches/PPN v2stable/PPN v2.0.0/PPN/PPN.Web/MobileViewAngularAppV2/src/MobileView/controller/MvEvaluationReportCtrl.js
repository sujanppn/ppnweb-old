(function (module) {
	function removeA(arr) {
		var what, a = arguments, L = a.length, ax;
		while (L > 1 && arr.length) {
			what = a[--L];
			while ((ax = arr.indexOf(what)) !== -1) {
				arr.splice(ax, 1);
			}
		}
		return arr;
	};

	module.controller('MvEvaluationReportCtrl', ['$scope', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService', '$compile',
		function ($scope, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService, $compile) {

			$scope.goToNetiveApp = function () {
				//call function here netive ..
				try {
					PPN.exitReportDetail();

				} catch (e) {
				}

				try {
					var obj = {
						FunctionName: "ExitEvaluationReport",
						EventMetaId: "",
						EventTitle: "",
						SurveyId: ""
					};
					PPN.exitWebView(JSON.stringify(obj));
				} catch (e) {

				}
			};

			$scope.userType = window.GlbUserType ? window.GlbUserType.toLowerCase() : "";
			$scope.isCoachAdmin = false;
			$scope.isCoachExecutive = false;
			$scope.isCoach = false;
			$scope.isPlayer = false;

			if ($scope.userType == 'coach' || $scope.userType == 'Coach') {
				$scope.isCoach = true;
				if (GlbCoachRole && GlbCoachRole == 'Org_Admin') {
					$scope.isCoachAdmin = true;
				}
				if (GlbCoachRole && GlbCoachRole == 'Org_Executive') {
					$scope.isCoachExecutive = true;
				}
			}
			if ($scope.userType == 'player' || $scope.userType == 'Player') {
				$scope.isPlayer = true;
			}
			$scope._userTimeZoneOffSet = GlbUserTimeZoneOffSet;
			var _orgId = 0;
			if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
				_orgId = window.GlbOrganizationId;
			} else {
				//for browser ..
				if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
					_orgId = localStorage['_OrgId'];
				}
			}

			$scope._orgName = '';
			$scope._orgLogo = '';
			$scope._seasonName = '';

			if (window.GlbOrganizationName) {
				$scope._orgName = window.GlbOrganizationName;
			} else {
				$scope._orgName = "";
			}

			if (window.GlbOrganizationLogo) {
				$scope._orgLogo = window.GlbOrganizationLogo;
			} else {
				if (localStorage._OrgLogo) {
					$scope._orgLogo = apiBaseURL + localStorage._OrgLogo; //when open with browser
				} else {
					$scope._orgLogo = '';
				}
			}

			if (window.GlbSeasonName) {
				$scope._seasonName = window.GlbSeasonName;
			} else {
				$scope._seasonName = window.GlbSeasonName;
			}
			//--------------------------------------------------------
			var _currentDate = new Date();
			$scope._pageNumber = 1;
			$scope._pageSize = 5;
			$scope._isInjuredOnly = true;

			//create start Date
			//var date = new Date();
			//var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();
			//var d = new Date(); // today!
			//var x = 30; // go back 30 days!
			//d.setDate(d.getDate() - x);
			//var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

			var date = new Date();
			var currentYear = date.getFullYear();
			var currentMonth = date.getMonth() + 1;
			$scope._selectedPlayer = {};

			$scope.selectedYearS = '';
			$scope.selectedMonthS = '';  //(date.getMonth() + 1);
			$scope.selectedMonthNumS = '';
			$scope.searchSDate = '';
			$scope.searchEDate = '';

			$scope._month = new Array();

			$scope._month[0] = "Jan";
			$scope._month[1] = "Feb";
			$scope._month[2] = "Mar";
			$scope._month[3] = "Apr";
			$scope._month[4] = "May";
			$scope._month[5] = "Jun";
			$scope._month[6] = "Jul";
			$scope._month[7] = "Aug";
			$scope._month[8] = "Sep";
			$scope._month[9] = "Oct";
			$scope._month[10] = "Nov";
			$scope._month[11] = "Dec";
			var startYear = 2017;
			$scope.listOfYear = [];
			var createYears = function () {
				for (var i = startYear; i <= currentYear; i++) {
					$scope.listOfYear.push({
						"Value": i,
						"DisplayValue": i
					});
				}
			}; createYears();
			$scope._availabilityReportUserListHistory = [];
			//Search startDate creation..
            $scope.selectedYearS = (currentYear > 2017) ? (currentYear - 1) : startYear;

            $scope.selectedMonthS = $scope._month[(date.getMonth() - 1)];  //set previous month default
            if (date.getMonth() == 0) {
                $scope.selectedMonthS = $scope._month[(11)];
            }
          
            $scope.selectedMonthNumS = (date.getMonth()+1); // set default month number

			$scope.createSDate = function () {
				$scope.searchSDate = $scope.selectedMonthNumS + '/' + 1 + '/' + $scope.selectedYearS;
			};

			$scope.getSelectedItemMonthS = function (sm) {
				var index = $scope._month.indexOf(sm);
				$scope.selectedMonthS = sm;
				$scope.selectedMonthNumS = index + 1;
				$scope.createSDate();
			};

			$scope.getSelectedItemYearS = function (year) {
				$scope.selectedYearS = year;
				$scope.createSDate();
			};
			$scope.createSDate();
			//End search startDate creation..

			//Search EndDate creation..
			$scope.selectedYearE = currentYear;
			$scope.selectedMonthE = $scope._month[date.getMonth()];
			$scope.selectedMonthNumE = currentMonth;
			$scope.createEDate = function () {
				var lastDay = new Date(parseInt($scope.selectedYearE), parseInt($scope.selectedMonthNumE), 0);
				$scope.searchEDate = moment(lastDay.toString()).format('MM/DD/YYYY');
			};
			$scope.getSelectedItemMonthE = function (monthName) {
				var index = $scope._month.indexOf(monthName);
				$scope.selectedMonthE = monthName;
				$scope.selectedMonthNumE = index + 1;
				$scope.createEDate();
			};
			$scope.getSelectedItemYearE = function (year) {
				$scope.selectedYearE = year;
				$scope.createEDate();
			};
			$scope.createEDate();
			//Search EndDate creation...

			//***********Player List Report Section*********************//

			$scope.eventMetaId = 0;
			var fcll = 0;
			$scope._lookupActivity = [];
			$scope.filterByActivities = [];
			var playerGridColumns = [];
			var filteredActivityIds = [];
			$scope._showllAllPlayerFlag = false;

			$scope.startDateOnPlayer = "";
			$scope.eventLocation = "";

			$scope.FilterModel = {};
			$scope._listEvents = [];
			var filterOptions = {};

			$scope._listOfPlayersData = [];

			var pageNumber = 1;
			var pageSize = 20;

			var playerPageNo = 1;
			var playerPageSize = 20;

			var playerModel = {};
            $scope.listOfPlayerModel = {};

            $scope._isShowNoteSection = false;

			var modelEvent = {};
			$scope._listEvents = [];
			function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
			function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
			function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };
			$scope.pbTemplateSummary = {};


			var getPbTemplateCoachSummary = function (tryoutId) {
				API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {

					if (data.Data) {
						$scope.pbTemplateSummary.Strength = data.Data.Strength;
						$scope.pbTemplateSummary.Weakness = data.Data.Weakness;
						$scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
					}

				});
			}

			$scope._currentLogDates = [];
			var getEventList = function () {
				var dir = "asc";
				var field = "EventTitle";

				filterOptions = {};
				$scope.FilterModel.StartDate = $scope.searchSDate;
				$scope.FilterModel.EndDate = $scope.searchEDate;
				filterOptions = {
					OrganizationId: _orgId,
					PageNumber: pageNumber,
					PageSize: pageSize,
					Dir: dir,
					Field: field,
					SearchText: $scope.FilterModel.SearchText,
					StartDate: $scope.FilterModel.StartDate,
					EndDate: $scope.FilterModel.EndDate,
					TimeZoneIdentifier: $scope._userTimeZoneOffSet
				};

				API.getWithParams('/report/TryoutReportGet', filterOptions, { ShowLoader: true }).then(function (data) {
					if (data && data.Data) {
						modelEvent = data;
					}
					if (data && data.Data && data.Data.TryoutReportModel) {
						angular.forEach(data.Data.TryoutReportModel, function (item, key) {

							item.StartDate = $filter('date')(item.StartDate, "MM/dd/yyyy");
							//console.log(JSON.stringify(item));
							$scope._listEvents.push(item);
						});

						$scope._newActivityList = [];
						angular.copy($scope._listEvents, $scope._newActivityList);

						$scope._logDates = [];
						for (var i = 0; i < $scope._newActivityList.length; i++) {
							$scope._newActivityList[i].StartDate = moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY");
							if ($scope._logDates.indexOf(moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY")) < 0) {
								var formatedDate = moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY");

								$scope._logDates.push(formatedDate);
							}
							$scope._newActivityList[i].StartDate = moment.utc($scope._newActivityList[i].StartDate).format("MM/DD/YYYY");
						};

						var listOfFromattedLogDate = [];
						for (var i = 0; i < $scope._logDates.length; i++) {
							var arrayDate = $scope._logDates[i].split('/');
							var dateStr = arrayDate[1] + "-" + arrayDate[0] + "-" + arrayDate[2]; //DD-MM-YYYY
							listOfFromattedLogDate.push(dateStr);
						};

						listOfFromattedLogDate.sort(dmyOrdD);

						var finalList = [];
						for (var i = 0; i < listOfFromattedLogDate.length; i++) {
							var arrayDate = listOfFromattedLogDate[i].split('-');
							var strDate = arrayDate[1] + '/' + arrayDate[0] + '/' + arrayDate[2]; //MM/DD/YYYY
							finalList.push(strDate);
						};
						$scope._logDates = [];
						$scope._logDates = finalList;

					}
				}, function (err) {
					console.log(data);
				});
			};
			getEventList();


			$scope.getDataByDate = function (date) {
				try {
					return global.getMatchedListByProperty($scope._newActivityList, 'StartDate', date);
				} catch (e) {
					return [];
				}
			}


			var formatDate = function (data) {
				console.log(data);
				return moment(data).formate('MM/dd/yyyy');
			};
			$scope.getEventsData = function () {
				$scope._listEvents = [];
				pageNumber = 1;
				pageSize = 20;
				getEventList();
			};

			$scope.showDetailByEvent = function (item) {

			};
			$scope.playerGridColumns = [];

			var initPlayerGridColumns = function () {
				playerGridColumns = [
					{ field: "PlayerName", title: "Player", width: 150, id: "Player" },
					{ field: "BirthDate", title: "Birth Date", width: 80, id: "BirthDate" },
					{ field: "GradYear", title: "Grad Year", width: 35, id: "GradYear" },
					{ field: "UserEmail", title: "Email", width: 180, id: "Email" },
					{ field: "PhoneNumber", title: "Phone", width: 100, id: "Phone" }
				];
			}
			initPlayerGridColumns();

			var generateRows = function (data) {
				var template = "";
				var rows = "";
				for (var m = 0; m < data.TryoutReportPlayers.length; m++) {

					data.TryoutReportPlayers[m].GradYear = data.TryoutReportPlayers[m].GradYear ? data.TryoutReportPlayers[m].GradYear : "";
					data.TryoutReportPlayers[m].UserEmail = data.TryoutReportPlayers[m].UserEmail ? data.TryoutReportPlayers[m].UserEmail : "";
					data.TryoutReportPlayers[m].PhoneNumber = data.TryoutReportPlayers[m].PhoneNumber ? data.TryoutReportPlayers[m].PhoneNumber : "";
					data.TryoutReportPlayers[m].BirthDate = data.TryoutReportPlayers[m].BirthDate ? data.TryoutReportPlayers[m].BirthDate : "";

					template = "<tr>" +
						"<td class='cursorPointer'><a href='javascript:void(0)' ng-click='getCurrentPlayer(\"" + data.TryoutReportPlayers[m].UserId + "\"" + "," + "\"" + data.TryoutReportPlayers[m].TryoutId + "\");'>" + data.TryoutReportPlayers[m].PlayerName + "</span></td>" +
						"<td>" + $filter('date')(data.TryoutReportPlayers[m].BirthDate, "dd/MM/yyyy") + "</td>" +
						"<td>" + data.TryoutReportPlayers[m].GradYear + "</td>" +
						"<td>" + data.TryoutReportPlayers[m].UserEmail + "</td>" +
						"<td>" + data.TryoutReportPlayers[m].PhoneNumber + "</td>";

					var dt = null;
					for (var i = 0; i < $scope.filterByActivities.length; i++) {
						if ($scope.filterByActivities[i].IsChecked) {

							dt = global.getMatchedPropertyByProperty(data.TryoutReportPlayers[m].ActivityMeasurements, 'ActivityId', $scope.filterByActivities[i].PBActivityId, null);

							if (dt != null) {
								//template += "<td>" + ($scope.FilterModel.ShowEvaluationPoint == true ? dt.EvaluationPoint : dt.MeasuredValue) + "</td>";
								//template += "<td>" + dt.ActivityRank + "</td>";

								template += "<td>" + dt.MeasuredValue + "</td>";


								if (dt.EvaluationPoint && dt.EvaluationPoint >= 0) {
									//  var color = dt.ColorCode;
									if (dt.ColorCode && dt.ColorCode != "") {
										template += "<td style='background-color:" + dt.ColorCode + ";color:white;'>" + dt.EvaluationPoint + "</td>";
									} else {
										template += "<td>" + dt.EvaluationPoint + "</td>";
									}
								} else {
									template += "<td>" + dt.EvaluationPoint + "</td>";
								}

								//template += "<td>" + dt.EvaluationPoint + "</td>";
								template += "<td>" + dt.ActivityRank + "</td>";

							}
							else {
								template += "<td></td>";
								template += "<td></td>";
								template += "<td></td>";
							}
							dt = null;
						}
					}
					var averageRanking = "";
					if (data.TryoutReportPlayers[m].AverageRanking) {
						averageRanking = data.TryoutReportPlayers[m].AverageRanking;
					}
					template += "<td>" + averageRanking + "</td>" +
						"</tr>";

					$("#tableTbody").append(template);
					//rows += template;
				}
				$timeout(function () {
					var elem = $("#tableTbody");
					//elem.html('').append(rows);
					$compile(elem.contents())($scope);
				}, 500);
			};
			$scope.IsAllChecked = true;
			$scope._selectAllActivity = function () {
				if ($scope.IsAllChecked) {
					for (var i = 0; i < $scope.filterByActivities.length; i++) {
						$scope.filterByActivities[i].IsChecked = true;
					}
				} else {

					for (var i = 0; i < $scope.filterByActivities.length; i++) {
						$scope.filterByActivities[i].IsChecked = false;
					}
				}
				$scope._reloadTryOutRptPlayerLst();
			}

			var getTryoutReportPlayerGet = function () {
				filteredActivityIds = [];
				if (!$scope.eventMetaId || !$scope.filterByActivities.length) {
					return;
				}
				else {
					for (var i = 0; i < $scope.filterByActivities.length; i++) {
						if ($scope.filterByActivities[i].IsChecked) {
							filteredActivityIds.push($scope.filterByActivities[i].PBActivityId);
						}
					}
				}
				var filterOptions = {
					EventMetaId: $scope.eventMetaId,
					ActivityIds: filteredActivityIds.toString(),
					PageNumber: playerPageNo,
					PageSize: playerPageSize,
					Dir: '',
					Field: '',
					ShowAllPlayer: $scope._showllAllPlayerFlag,
					ShowAll: true
				};
				if (filterOptions.ActivityIds) {
					API.getWithParams('/report/TryoutReportPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
						playerModel = {};
						data = data.Data;
						playerModel = data;
						generateRows(playerModel);

						angular.forEach(data.TryoutReportPlayers, function (item, Key) {
							$scope._listOfPlayersData.push(item);
						});
					});
				}
			};
			var getEvalScoreColumnName = function (activityName) {
				return "Col_" + activityName.split(" ").join("") + "_evalscore";
			}
			var generatePlayerGridColumns = function () {
				playerGridColumns = [];
				$scope.playerGridColumns = [];

				initPlayerGridColumns();
				var title = "";
				for (var i = 0; i < $scope.filterByActivities.length; i++) {
					if ($scope.filterByActivities[i].IsChecked) {

						title = $scope.filterByActivities[i].ActivityName;
						if ($scope.filterByActivities[i].MeasurementUnit != null) {
							title += "(" + $scope.filterByActivities[i].MeasurementUnit + ")";
						}
						playerGridColumns.push({
							id: $scope.filterByActivities[i].ActivityName.split(' ').join(''),
							field: "",
							title: title,
							width: 65,
							sort: false
						});

						playerGridColumns.push({
							id: $scope.filterByActivities[i].ActivityName.split(' ').join('') + "_EvalScore",
							field: getEvalScoreColumnName($scope.filterByActivities[i].ActivityName),
							title: "Score",
							width: 33,
							sort: true
						});

						playerGridColumns.push({
							id: $scope.filterByActivities[i].ActivityName.split(' ').join('') + "_Rank",
							field: "",
							title: "Rank",
							width: 33,
							sort: false
						});
					}
				}
				playerGridColumns.push({
					id: "OverallRank",
					field: "",
					title: "Overall Rank",
					sort: false,
					width: 42
				});
				angular.copy(playerGridColumns, $scope.playerGridColumns);
				getTryoutReportPlayerGet();
			};

			var getActivityLookupByTemplateId = function (pbTemplateId) {

				$scope._lookupActivity = [];
				$scope.filterByActivities = [];

				API.get('/activitybuilder/GetActivityDetailsByPBTemplateId/' + pbTemplateId, { ShowLoader: true }).then(function (data) {
					//$scope._lookupActivity = data.Data;

					//for (var i = 0; i < $scope._lookupActivity.length; i++) {
					//    $scope._lookupActivity[i].IsChecked = true;
					//}
					//$scope.filterByActivities = data.Data;


					var tempArray = [];
					tempArray = data.Data;
					if (tempArray.length) {
						for (var i = 0; i < tempArray.length; i++) {
							var _pbActivityId = global.getMatchedPropertyByProperty($scope._lookupActivity, "PBActivityId", tempArray[i].PBActivityId, "PBActivityId");
							if (!_pbActivityId) {
								$scope._lookupActivity.push(tempArray[i]);
							}
						}
					}
					for (var i = 0; i < $scope._lookupActivity.length; i++) {

						$scope._lookupActivity[i].IsChecked = true;
					}

					$scope.filterByActivities = $scope._lookupActivity;

					generatePlayerGridColumns();
				});

			};

			$scope.getPlayerList = function (eventInfo) {
				playerPageNo = 1;
				playerPageSize = 20;
				$scope._listOfPlayersData = [];
				$("#tableTbody").empty();
				playerGridColumns = [];
				$scope.playerGridColumns = [];
				$scope.eventMetaId = eventInfo.EventMetaId;
				$scope.eventTitle = eventInfo.EventTitle;
				$scope.startDateOnPlayer = eventInfo.StartDate;
				$scope.eventLocation = eventInfo.Location;
				if (!eventInfo.ProgramTemplateId) {
					alert('Program template not assigned !');
					return;
				}
				else {
					getActivityLookupByTemplateId(eventInfo.ProgramTemplateId);
					initSlider.callSlider('#playerListSlider');
				}
			}
			$scope.showMore = function () {

				pageNumber++;
				if (pageNumber <= modelEvent.Data.Pagination.TotalPages) {
					getEventList();
				}
			};
			$scope.showMorePlayers = function () {
				playerPageNo++;
				if (playerPageNo <= playerModel.Pagination.TotalPages) {
					getTryoutReportPlayerGet();
				}
			};


			$scope.organizatoinRatingList = [];

			var notesDetails = function (orgId) {
				API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + orgId).then(function (data) {
					$scope.organizatoinRatingList = [];
					if (data && data.ScoreColorList.length > 0) {
                        $scope.organizatoinRatingList = data.ScoreColorList;

                        angular.forEach($scope.organizatoinRatingList, function (item, key) {
                            if (item.EvaluationDescription) {
                                $scope._isShowNoteSection = true;
                            }
                        });

					}
				});
			};




			$scope._reloadTryOutRptPlayerLst = function () {
				playerPageNo = 1;
				playerPageSize = 20;
				$("#tableTbody").empty();
				generatePlayerGridColumns();
			};
			var currentPlayerInfo = {};
			$scope.playerInfoWithADModel = {};
			$scope.defaultImg = '';
			$scope.defaultImg = baseURL + '/Content/images/dummy-profile-img.png';
			var getPlayerDetailsWithActivites = function (playerId) {

				API.get('/orgplayer/PlayerDetailsofTryout/' + $scope.eventMetaId + '/' + playerId, { ShowLoader: true }).then(function (data) {

					$scope.playerInfoWithADModel = data.Data;

					var orderedActivityList = [];
					var list = [];
					list = $scope.playerInfoWithADModel.ActivityMeasurements;

					angular.forEach($scope.filterByActivities, function (item, key) {
						var model = global.getMatchedPropertyByProperty(list, "ActivityId", item.PBActivityId);

						if (model && model.MeasuredValueList && model.MeasuredValueList.MeasuredValue.length) {
							removeA(model.MeasuredValueList.MeasuredValue, 'N/A');
							removeA(model.MeasuredValueList.MeasuredValue2, 'N/A');
							removeA(model.MeasuredValueList.MeasuredValue3, 'N/A');
						}

						if (model && model.MeasuredValueList && model.MeasuredValueList.EvaluationPoint.length) {
							model.MeasuredValueList.EvaluationPoint = model.MeasuredValueList.EvaluationPoint.filter(function (returnableObjects) {
								return returnableObjects.Code != 'NULL';
							});
						}


						orderedActivityList.push(model);
					})

					$scope.playerInfoWithADModel.ActivityMeasurements = [];

					$scope.playerInfoWithADModel.ActivityMeasurements = orderedActivityList;

					initSlider.callSlider('#playerListDetailSlider');
					//setTimeout(function () {
					//    $('.grid').isotope({
					//        itemSelector: '.grid-item',
					//        percentPosition: true,
					//        masonry: {
					//            columnWidth: '.grid-sizer'
					//        }
					//    });
					//}, 1000);
				});
			};

			//  var currentTryoutId = 0;
			$scope.getCurrentPlayer = function (UserId, tryoutId) {

				// currentTryoutId = tryoutId;
				var data = global.getMatchedPropertyByProperty($scope._listOfPlayersData, 'UserId', UserId, null);
				if (data) {
					currentPlayerInfo = data;
					getPlayerDetailsWithActivites(currentPlayerInfo.UserId);

					getPbTemplateCoachSummary(tryoutId);
					notesDetails(_orgId);
				}
			};

			// Windows Size detection
			$scope.windowSize = $(window).width();
			$(window).resize(function () {
				$scope.$apply(function () {
					$scope.windowSize = $(window).width();
				});

			});

			// Windows Size detection
			$scope.windowSize = $(window).width();
			$(window).resize(function () {
				$scope.$apply(function () {
					$scope.windowSize = $(window).width();
				});

			});

		}]);

})(angular.module('MobileViewModule'));

