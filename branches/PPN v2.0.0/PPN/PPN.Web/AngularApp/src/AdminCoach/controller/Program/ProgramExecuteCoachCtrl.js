
(function (module) {

	module.controller('ProgramExecuteCoachCtrl', ['$scope', 'API', '$compile', '$location', 'blockUI', '$timeout', '$rootScope', '$http',
		'FileService', 'localStorageService', 'sharedEventDataService', 'dialogService',
		function ($scope, API, $compile, $location, blockUI, $timeout, $rootScope, $http, FileService, localStorageService,
			sharedEventDataService, dialogService) {

			var path = $location.search();
			var userID = localStorageService.userId;
			var _orgId = localStorageService.getOrgId();
			var eventMetaID = '', tryoutID = '';
			var showAllInvitees = false;
			$scope.currentPlayerJerseryNumber = '';

			var currentActivityPrev = {};

			$scope._isPlayerNameClick = false;

			var initScopeVariables = function () {
				$scope.isCoach = localStorage._UserType == 'Coach' ? true : false;
				$scope.isProgramExecuteEnabled = false;
				$scope._playerDetail = {};
				$scope._userFullName = localStorageService.myFullName();
				$scope.isAdminHideShow = false;
				$scope.isAdminHideShow = global.isOrgAdmin();
				$scope._eventFee = 0;
				$scope._isSingUpRequred = false;
				$scope._evtData = {};
				$scope.searchPlayers = '';
				$scope.playersList = [];
				$scope.currentTab = '';
				$scope._programDetail = {};
				$scope._activityGroupJson = {};
				$scope.scoreSetting = {};
				var d = new Date().toString();
				$scope.localTimezone = d.substring(d.indexOf("("), d.length);
				$scope.currentDate = moment().toISOString();
				$scope.currentActivity = {};
				$scope.activityDescription = "";
				$scope.currentProgramTypeCode = "";
				$scope.currentPlayerJerseryNumber = "";
			}

			var programExecuteListener = function (eventMetaId, showAllInviteesFlag) {
				initScopeVariables();
				eventMetaID = eventMetaId;
				showAllInvitees = showAllInviteesFlag === true ? true : false;
				getColorCodes();

				var evtDetail = sharedEventDataService.getData();

				if (evtDetail && evtDetail.EventMetaId && evtDetail.EventMetaId == eventMetaID) {
					$scope._evtData = evtDetail;
					showAllInvitees = $scope._evtData.IsSignUpRequired ? false : true;
					getPbTemplateDetail($scope._evtData.ProgramTemplateId);
					getTryoutPlayerList();
				}
				else {

					var detailParams = {
						EventMetaId: eventMetaID,
						OwnerOrganizationId: _orgId,
						UserTimezone: global.userTimezoneOffset,
						OverrideByEventTimeZone: true
					};
					API.getWithParams('/Scheduler/GetEventDetailById', detailParams).then(function (data) {
						$scope._evtData = data;
						showAllInvitees = $scope._evtData.IsSignUpRequired ? false : true;
						getTryoutPlayerList();
						getPbTemplateDetail($scope._evtData.ProgramTemplateId);
					});
				}

				$timeout(function () {
					global.slideModalShow('#executeProgram', '.page-header', 'F', { "z-index": "10020" });
				}, 499);
			}

			$scope.$on('eventIdForProgramExecute', function (event, data, showAllInviteesFlag) {
				programExecuteListener(data, showAllInviteesFlag);
			});

			// call from Tryour regristrant page
			$rootScope.rs_eventIdForProgramExecute = function (data, showAllInviteesFlag) {
				programExecuteListener(data, showAllInviteesFlag);
			};

			//switch to Tryout view
			$scope.executeTryout = function () {

				//var n = window.location.href.indexOf("admin-c#/evaluation");
				//$rootScope.rs_executeTryout(n > -1);

				//shared event detail service
				if ($scope._evtData) {
					sharedEventDataService.resetData();
					sharedEventDataService.setData($scope._evtData);
				}

				$scope.$parent.openEvaluationPage(eventMetaID);

			}

			var getTryoutPlayerList = function (isCallback) {
				var filterOptions = {
					Page: 1,
					PageSize: 500,
					Field: 'FullName',
					Direction: 'asc',
					EventMetaId: eventMetaID,
					PositionIdList: '',
					OwnerOrganizationId: _orgId,
					SearchText: '',
					AllInvitees: showAllInvitees ? showAllInvitees : false,
					ShowAll: true
				};

				API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
					if (data && data.Data) {
						data = data.Data;
						$scope.playersList = data['TryoutPlayers'];

						if ($scope.playersList.length) {
							var user = $scope.playersList[0];
							$scope.currentPlayerJerseryNumber = user.JerseyNumber;
						}

						if (isCallback && $scope.playersList.length === 1) {
							var user = $scope.playersList[0];
							userID = user.UserId;

							$scope.currentPlayerJerseryNumber = user.JerseyNumber;
							$scope.getUserDataByActivityId($scope.executedActivity.ActivityId, user);
						}

						if (userID) {
							$timeout(function () {
								$('.pl-list').removeClass('active-orange');
								$('#try-' + userID).addClass('active-orange');
							}, 100);
						}
					}
				});
			};

			//get program template
            var getPbTemplateDetail = function (_pbTemplateId) {
                API.get("/programbuilder/GetDetails/" + _pbTemplateId + "/" + false + "/" + 0 + "/" + eventMetaID, { ShowLoader: true }).then(function (data) {
					$scope._programDetail = data.Data;
					if ($scope._programDetail && $scope._programDetail.ActivitiesJson && $scope._programDetail.ActivitiesJson.length) {
						$scope.getActivityTemplateByGroupId($scope._programDetail.ActivityGroupJson[0].Id);
					}
				});
			}

			//get section & activity list acc to activity group id
			$scope.getActivityTemplateByGroupId = function (actGroupId) {
				$scope._activityGroupJson = {};
				if ($scope._programDetail && $scope._programDetail.ActivitiesJson.length) {
					$scope._activityGroupJson = global.getMatchedPropertyByProperty($scope._programDetail.ActivitiesJson, "ActivityGroupId", actGroupId, null);
					$(".actGrp").removeClass("current");
					$("#actGrp" + actGroupId).addClass("current");
				}
			};

			//get activity description
			var getActivityDetail = function (ptActivityId) {
				if (ptActivityId) {
					//API.get('/activitybuilder/getdetails/' + acitivityId).then(function (data) {
					API.get('/activitybuilder/ProgramTemplateActivityGetDetails/' + ptActivityId).then(function (data) {
						data = data.Data;
						if (data) {
							$scope.activityDescription = data.Description;
						}
					});
				}
			};

			//Show activity detail
			$scope._previewActivity = function (ptActivityId, activityId) {
				if (ptActivityId) {
					$rootScope.rs_ActivityPreview(ptActivityId, activityId);
				}
			};

			//execute activity
			$scope.executeActivity = function (activity) {

				$scope.currentProgramTypeCode = "";

				$scope.currentProgramTypeCode = $scope._evtData.ProgramTypeCode;

				$scope.currentActivityId = activity.ActivityId;
				$scope.executedActivity = activity;
				getActivityDetail(activity.PBTemplateActivityId);

				//clear old logs
				$scope._playerActivityLogData = [];
				$scope._pastLogList = [];
				$scope._logDates = [];

				$timeout(function () {
					getMeasurementValueOptions();
					global.slideModalShow('#executeActivity', '.page-header', 'F');
				}, 499);




				if ($scope.playersList.length > 0) {

					userID = $scope.playersList[0].UserId;
					var tryoutId = $scope.playersList[0].TryOutId;
					tryoutID = tryoutId;


					getPlayerDetail(eventMetaID, userID);
					getActivityDataByTryoutId(tryoutId, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);

					getPbTemplateCoachSummary(tryoutID);

					$timeout(function () {
						$('.pl-list').removeClass('active-orange');
						$('#try-' + userID).addClass('active-orange');
					}, 100);
				}
			}



			//used for switching players for an activity
			$scope.getUserDataByActivityId = function (activityMasterId, user) {

				$scope._isPlayerNameClick = true;

				$scope.currentPlayerJerseryNumber = user.JerseyNumber;
				//clear old logs
				$scope._playerActivityLogData = [];
				$scope._pastLogList = [];
				$scope._logDates = [];

				$("#currentLogTab").trigger("click");

				if ($scope.playersList.length > 0) {
					userID = user.UserId;
					tryoutID = user.TryOutId;

					getPlayerDetail(eventMetaID, userID);
					getActivityDataByTryoutId(tryoutID, activityMasterId, $scope.executedActivity.PBTemplateActivityId);

					getPbTemplateCoachSummary(tryoutID);

					setTimeout(function () {
						$('.pl-list').removeClass('active-orange');
						$('#try-' + userID).addClass('active-orange');
					}, 100);
				}
			}

			var currentTabId = 0;

			var getEvaluationColor = function () {
				var tempAvgScore = $scope.currentActivity.AverageScore;
				if (tempAvgScore.toString().indexOf('.') !== -1 && tempAvgScore.toString().indexOf('.') !== '-1') {
					tempAvgScore = parseInt(tempAvgScore.toString().substring(0, tempAvgScore.toString().indexOf('.')));
				}
				$scope.currentActivity['EvaluationColor'] = global.getMatchedPropertyByProperty($scope.scoreSetting['ScoreColorList'], 'EvaluationPoint', tempAvgScore, 'EvaluationColor');
			}

			var getPlayerDetail = function (eventMetaId, userId) {
				$scope.searchPlayers = '';
				API.get('/Scheduler/GetPlayerExecuteInfo/' + eventMetaId + '/' + userId).then(function (data) {
					data = data.Data;


					if (data) {
						tryoutID = data.TryOutId;
						//data.SportsDominants = JSON.parse(data.SportsDominants);
						if (!data.UserProfileImage) {
							data.UserProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
						}

						if (!data['GraduationYear']) {
							data['GraduationYear'] = 'N/A';
						}

						if (!data['Weight']) {
							data['Weight'] = 'N/A';
						}
						else {
							data['Weight'] = data['Weight'] + ' lbs';
						}

						if (!data['HeightFeet']) {
							data['HeightFeet'] = '0 ft.'
						}

						if (!data['HeightInch']) {
							data['HeightInch'] = '0 inch.';
						}

						if (data['HeightFeet'] === '0 ft.' && data['HeightInch'] === '0 inch.') {
							data['HeightString'] = 'N/A';
						}
						else {
							data['HeightString'] = data['HeightFeet'] + ' ft. ' + data['HeightInch'] + ' inch.';
						}

						if (!data['PositionName']) {
							data['PositionName'] = '';
						}
						else {
							data['PositionName'] = '(' + data['PositionName'] + ')';
						}

						if (!data['SeasonTeamName']) {
							data['SeasonTeamName'] = 'N/A';
						}
						$scope._playerDetail = data;

						$scope._playerDetail.EvaluationCoaches = localStorage['_FirstName'] + ' ' + localStorage['_LastName'];
						if ($scope._isPlayerNameClick == false) {
							getTryoutPlayerList();
						}
					}
				});
			};

			var getMaxSetOrder = function (arr) {
				if (!arr || !arr.length) {
					return 0;
				}
				else {
					return Math.max.apply(Math, arr.map(function (o) { return o.SetOrder; }));
				}

			}

			var evaluationReady = false;
			var getActivityDataByTryoutId = function (tryoutId, activityId, pbTemplateActivityId) {
				evaluationReady = false;
				var url = "/Scheduler/GetPlayerEvaluationByActivityId/" + tryoutId + '/' + activityId + '/' + pbTemplateActivityId;
				API.get(url, { ShowLoader: true }).then(function (data) {
					//current activity data
					data = data.Data;
					//if (!data["MeasuredValue"] || data["MeasuredValue"] === '0') {
					//    data["MeasuredValue"] = "";
					//}
					//if (!data["MeasuredValue2"] || data["MeasuredValue2"] === '0') {
					//    data["MeasuredValue2"] = "";
					//}
					//if (!data["MeasuredValue3"] || data["MeasuredValue3"] === '0') {
					//    data["MeasuredValue3"] = "";
					//}

					if (data["MeasuredValue"] || data["MeasuredValue2"] || data["MeasuredValue3"]) {
						$scope.showUpdateLogBtn = true;
					}
					else {
						$scope.showUpdateLogBtn = false;
					}

					//default
					data.Sets = getMaxSetOrder(data.ActivitySets);
					if (!data.Sets) {
						data.Sets = 1;
					}
					else {
						data.Sets = data.Sets + 1;
					}
					data.Reps = 1;

					$scope.currentActivity = data;
					currentActivityPrev = {};

					angular.copy(data, currentActivityPrev);

					$scope.currentActivity.EvaluationPoint = $scope.currentActivity.EvaluationPoint == null ? -1 : $scope.currentActivity.EvaluationPoint;

					setTimeout(function () {
						evaluationReady = true;
					}, 499);

					//group by dates
					groupCurrentLog();

				});
			}

			$scope._currentLogDates = [];
			var groupCurrentLog = function () {
				$scope._currentLogDates = [];
				var _tempList = [];
				angular.copy($scope.currentActivity.ActivitySets, _tempList);
				var tempCurrentLogDates = [];
				for (var i = 0; i < _tempList.length; i++) {
					if (tempCurrentLogDates.indexOf(moment.utc(_tempList[i].LoggedDate).format("MM/DD/YYYY")) < 0) {
						var formatedDate = moment.utc(_tempList[i].LoggedDate).format("MM/DD/YYYY");
						tempCurrentLogDates.push(formatedDate);
					}
				};
				var listOfCurrentFromattedLogDate = [];
				for (var i = 0; i < tempCurrentLogDates.length; i++) {
					var arrayDate = tempCurrentLogDates[i].split('/');
					var dateStr = arrayDate[1] + "-" + arrayDate[0] + "-" + arrayDate[2]; //DD-MM-YYYY
					listOfCurrentFromattedLogDate.push(dateStr);
				};
				listOfCurrentFromattedLogDate.sort(dmyOrdD);
				var finalCurrentLodDateList = [];
				for (var i = 0; i < listOfCurrentFromattedLogDate.length; i++) {
					var arrayDate = listOfCurrentFromattedLogDate[i].split('-');
					var strDate = arrayDate[1] + '/' + arrayDate[0] + '/' + arrayDate[2]; //MM/DD/YYYY
					finalCurrentLodDateList.push(strDate);
				};
				$scope._currentLogDates = finalCurrentLodDateList;
			};

			$scope.getCurrentLogDataByDate = function (date) {
				var arrayDate = date.split('/');
				var tempDate = arrayDate[2] + '-' + arrayDate[0] + '-' + arrayDate[1];//YYYY-MM-DD
				try {
					var data = global.getMatchedListByProperty($scope.currentActivity.ActivitySets, 'LoggedDate', tempDate);
					return data;
				} catch (e) {
					return [];
				}
			};

			var getMeasurementValueOptions = function () {

				var colorValueTemplate = kendo.template($("#colorValueTemplate").html());
				var colorOptionTemplate = kendo.template($("#colorOptionTemplate").html());
				try {
					if (!$scope.scoreSetting.EvaluationScore.UseColorCode) {
						colorValueTemplate = kendo.template($("#colorOptionTemplate2").html());
						colorOptionTemplate = kendo.template($("#colorValueTemplate2").html());
					}
				} catch (e) { }

				$scope.measurementValueOptions = {
					dataSource: $scope.scoreSetting['ScoreColorList'],
					dataTextField: "EvaluationColor",
					dataValueField: "EvaluationPoint",
					valueTemplate: colorValueTemplate,
					template: colorOptionTemplate
				};

				var template = '<select kendo-drop-down-list ng-show="_programDetail.UseScore==true && !currentActivity.IsComplete && !currentActivity.IsSkipped"' +
					' ng-model="currentActivity.EvaluationPoint" ng-change="saveEvaluationPoint(currentActivity.EvaluationPoint)" k-options="measurementValueOptions"'
					+ ' class="agi-evl-control" k-option-label="\'Select\'"></select>';
				var element = $('#eval-point-container').html('').append(template);
				$compile(element.contents())($scope);
			};

			var getColorCodes = function () {
				API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + _orgId).then(function (data) {
					var colorList = [{ EvaluationColor: '#000', EvaluationPoint: -1, DisplayText: 'N/A' }];
					angular.forEach(data['ScoreColorList'], function (obj, key) {
						colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
					});
					data['ScoreColorList'] = colorList;
					$scope.scoreSetting = data;
				});
			}

			$scope.selectInputText = function (e) {
				setTimeout(function () {
					$(e.target).select();
				}, 0);
			}

			$scope.executeProgramCloseBtn = function () {
				$scope.searchPlayers = '';
				global.slideModalShow('#executeProgram', '.page-header');
			};

			$scope.executeProgramCompExp = function () {
				var configs = {
					'z-index': '10020'
				};
				$timeout(function () {
					global.slideModalMinMax('#executeProgram', '.page-header', 'F', configs);
				}, 100);
			};

			/*Activity media*/

			$scope.loadVideo = function (videos) {
				if (videos !== null && videos.length > 0) {
					var _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + videos[0].ActivityFileId + "?access_token=" + localStorage._Token;

					var videlem = document.createElement("video");
					videlem.controls = "true";
					var sourceMP4 = document.createElement("source");
					sourceMP4.type = "video/mp4";
					sourceMP4.src = _tempVideoPath;
					videlem.appendChild(sourceMP4);

					$("#videoPreview").append(videlem);
					global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
				}
			}

			$scope.downloadPDF = function (files) {
				if (files !== null && files.length > 0) {
					FileService.download("/activitybuilder/getfile/" + files[0].ActivityFileId, files[0].FileName);
				}
			}

			$scope.previewImages = function (images) {
				var imgs = [];
				blockUI.start();
				for (var i = 0; i < images.length; i++) {
					$http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId).then(function (response) {
						if (response.status == 200) {
							imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
							if (i === images.length) {
								$.fancybox.open(imgs,
									{
										helpers: {
											thumbs: {
												width: 75,
												height: 50
											}
										}
									});
								blockUI.stop();
							}
						}
					});
				}
			}

			//youtube player
			$scope.openVideoPlayer = function (youtubeURL) {
				if (youtubeURL && youtubeURL.indexOf("youtube.com") > -1) {
					$rootScope.urlLink(youtubeURL);
					return;
				} else {
					window.open(youtubeURL, '_blank');
					return;
				}
			};

			var callBackAfterAddPlayer = function () {
				$scope._evtData.SignupCount += 1;
				getTryoutPlayerList();
			}

			//Add player section
			$scope._getPlayerListSlider = function () {
				var data = {};
				data.EventFee = $scope._evtData.FeeAmount || 0.00;
				data.EventMetaId = eventMetaID;
				data.IsSingUpRequred = $scope._evtData.IsSignUpRequired;
				$scope.$broadcast('openPlayersListSlider', data, callBackAfterAddPlayer);
			};

			//Execute activity
			$scope.executeActivityCloseBtn = function () {
				global.slideModalShow('#executeActivity', '.page-header');
			};

			$scope.executeActivityCompExp = function () {
				$timeout(function () {
					global.slideModalMinMax('#executeActivity', '.page-header');
				}, 100);
			};

			$scope.logActivityData = function (activity) {

				//if (activity.MeasurementUnit === 'Yes/No') {
				//    activity.MeasuredValue = activity.MeasuredValue == true ? 1 : 0;
				//}
				//if (activity.MeasurementUnit2 === 'Yes/No') {
				//    activity.MeasuredValue2 = activity.MeasuredValue2 == true ? 1 : 0;
				//}
				//if (activity.MeasurementUnit3 === 'Yes/No') {
				//    activity.MeasuredValue3 = activity.MeasuredValue3 == true ? 1 : 0;
				//}

				var model = {};
				model.TryoutId = $scope._playerDetail.TryOutId;
				model.PBTemplateActivityId = activity.ActivityId;
				model.MeasuredValue = activity.MeasuredValue;
				model.MeasuredValue2 = activity.MeasuredValue2;
				model.MeasuredValue3 = activity.MeasuredValue3;
				model.Reps = activity.Reps || 1;
				model.Strikes = 0;
				model.Balls = 0;
				model.AccuracyValue = 0;
				model.HasAccuracy = false;
				model.Duration = 0;
				if (activity.UseSet) {
					model.SetOrder = activity.Sets;
					model.Overwrite = activity.Overwrite || false;
				}
				var config = {
					ShowLoader: true,
					ShowSuccessMessage: false
				};

				API.post('/ProgramBuilder/PlayerActivityMeasurementLog', JSON.stringify(model), config).then(function (data) {
					if (data.MsgCode === 'DUP') {
						var warningMsg = "";
						if (data.Message && data.Message.length) {
							warningMsg = data.Message[0].Value;
						}
						else {
							warningMsg = "You have already logged measurements for give set & rep";
						}
						warningMsg += ". Do you want to replace that log?";

						dialogService.showDialog("Duplicate Warning", warningMsg).then(function () {
							activity.Overwrite = true;
							$scope.logActivityData(activity);
						}, function () {
							//if (activity.UseSet) {
							//activity.MeasuredValue = '';
							//activity.MeasuredValue2 = '';
							//activity.MeasuredValue3 = '';
							//}
						});
					}
					else {
						getActivityDataByTryoutId(tryoutID, activity.ActivityMasterId, activity.ActivityId);
						//if (activity.UseSet) {
						//activity.MeasuredValue = '';
						//activity.MeasuredValue2 = '';
						//activity.MeasuredValue3 = '';
						//activity.Reps = 1;
						//activity.Sets = 1;
						//}
					}
				});
			};

			var setStartDateAndEndDate = function () {
				var date = new Date();
				$scope.month = date.getMonth() + 1;
				$scope.year = date.getFullYear();
				var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
				$scope._startDate = 01 + '/' + 01 + '/' + ($scope.year - 1);
				$scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
			};

			function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
			function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
			function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };

			$scope.getLogDataByDate = function (date) {
				try {
					//return global.getMatchedListByProperty($scope._pastLogList, 'ActivityMeasuredDate', date);
					return global.getMatchedListByProperty($scope._pastLogList, 'EventStartDate', date);
				} catch (e) {
					return [];
				}
			}

			$scope.getActivityLogPastData = function () {
				setStartDateAndEndDate();
				var getModel = {};
				getModel.FromDate = $scope._startDate;
				getModel.ToDate = $scope._endDate;
				getModel.UserId = $scope._playerDetail.UserId;
				getModel.PBActivityIds = $scope.currentActivityId.toString();
				getModel.OrganizationId = _orgId;

				$scope._playerActivityLogData = [];
				$scope._pastLogList = [];
				$scope._logDates = [];
				API.getWithParams('/report/PlayerActivityLogReport', getModel, { ShowLoader: true }).then(function (data) {
					var data = data.Data;
					if (data && data.length) {
						$scope._playerActivityLogData = data;
						$scope._pastLogList = [];

						angular.copy($scope._playerActivityLogData, $scope._pastLogList);

						if ($scope._selectedActivityData && $scope._selectedActivityData.ActivitySets.length) {
							var currentActivitySetId = $scope._selectedActivityData.ActivitySets[$scope._selectedActivityData.ActivitySets.length - 1].ActivitySetId;
							var index = global.functiontofindIndexByKeyValue($scope._pastLogList, "PlayerActivitySetId", currentActivitySetId);

							if (index != null) {
								$scope._pastLogList.splice(index, 1);
							}
						}
						var logDates = [];
						//for (var i = 0; i < $scope._pastLogList.length; i++) {
						//    $scope._pastLogList[i].ActivityMeasuredDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
						//    if (logDates.indexOf(moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY")) < 0) {
						//        //formatted date
						//        logDates.push(moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY"));
						//    }
						//    $scope._pastLogList[i].ActivityMeasuredDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
						//};


						for (var i = 0; i < $scope._pastLogList.length; i++) {
							$scope._pastLogList[i].EventStartDate = moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY");
							if (logDates.indexOf(moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY")) < 0) {
								var formatedDate = moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY");
								logDates.push(formatedDate);
							}
							$scope._pastLogList[i].EventStartDate = moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY");
						};

						var listOfFromattedLogDate = [];
						var arrayDate, dateStr;
						for (var i = 0; i < logDates.length; i++) {
							arrayDate = logDates[i].split('/');
							dateStr = arrayDate[1] + "-" + arrayDate[0] + "-" + arrayDate[2]; //DD-MM-YYYY
							listOfFromattedLogDate.push(dateStr);
						};
						listOfFromattedLogDate.sort(dmyOrdD);
						var finalList = [];
						for (var i = 0; i < listOfFromattedLogDate.length; i++) {
							arrayDate = listOfFromattedLogDate[i].split('-');
							strDate = arrayDate[1] + '/' + arrayDate[0] + '/' + arrayDate[2]; //MM/DD/YYYY
							finalList.push(strDate);
						};
						$scope._logDates = [];
						$scope._logDates = finalList;
					}
				});
			};

			$scope.deleteActivityLog = function (activitySetId) {
				var pbtActivityId = $scope.executedActivity.PBTemplateActivityId;
				var deleteUrl = '/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + tryoutID + '/' + pbtActivityId;
				var useSet = $scope.currentActivity.UseSet;
				if (useSet) {
					deleteUrl = '/Scheduler/PlayerActivityMeasurementDelete/' + tryoutID + '/' + pbtActivityId + '/' + activitySetId;
				}

				dialogService.showDialog("Delete Confirmation", "Do you want to delete this log?").then(function (res) {
					API.delete(deleteUrl, { ShowLoader: true }).then(function (data) {
						//refresh log
						getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);
						$scope.getActivityLogPastData();
					});
				});
			};

			//save evaluation point
			$scope.saveEvaluationPoint = function (point) {

				if (point === undefined || point === '' || point === "null" || !evaluationReady) {
					return;
				}
				if (point < 0 || point === '-1') {
					point = null;
				}

				var model = {
					TryoutId: tryoutID,
					PBTemplateActivityId: $scope.executedActivity.PBTemplateActivityId,
					EvaluationPoint: point
				};
				API.post('/ProgramBuilder/PlayerActivityMeasurementEvaluation', JSON.stringify(model)).then(function (data) {
					//show evaluation point
					if (model.Data) {
						for (var i = 0; i < model.Data.Activities.length; i++) {
							model.Data.Activities[i].EvaluationPoint = model.Data.Activities[i].EvaluationPoint == null ? -1 : model.Data.Activities[i].EvaluationPoint;
						}
					}
				});
			};

			//skip, complete
			$scope._skipCurrentActivity = function () {
				API.post('/Scheduler/SetActivitySkip/' + tryoutID + '/' + $scope.executedActivity.PBTemplateActivityId + '/' + true).then(function (data) {
					getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);
				});
			};

			$scope._undoSkippedCurrentActivity = function () {
				API.post('/Scheduler/SetActivitySkip/' + tryoutID + '/' + $scope.executedActivity.PBTemplateActivityId + '/' + false).then(function (data) {
					getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);
				});
			};

			$scope._setAsIncompleteCurrentActivity = function () {
				API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutID + '/' + $scope.executedActivity.PBTemplateActivityId + '/' + false).then(function (data) {
					getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);
				});
			};

			$scope._setAsCompleteCurrentActivity = function () {

				API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutID + '/' + $scope.executedActivity.PBTemplateActivityId + '/' + true + '/' + $scope._playerDetail.UserId).then(function (data) {
					getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);
				});
			};

			$scope.getAttendeeList = function () {
				global.slideModalShow('#attendeeSlider', '.page-header', 'M');
			}

			// view attendees - showWhoAreSigning
			//$scope.$parent._peCallback = getTryoutPlayerList;

			$scope._viewAttendees = function () {

				$scope.$parent._signUpRequired.EventMetaId = $scope._evtData.EventMetaId;
				if ($scope.$parent._eventDetail) {
					$scope.$parent._eventDetail.EventMetaId = $scope._evtData.EventMetaId;
					$scope.$parent._eventDetail._peCallback = getTryoutPlayerList;
				}
				else {
					$scope.$parent._eventDetail = {
						EventMetaId: $scope._evtData.EventMetaId,
						_peCallback: getTryoutPlayerList
					}
				}
				$scope.$parent.showWhoAreSigning();

				setTimeout(function () {
					global.overlayFix('#sign_up_required');
				}, 500);

			};

			$scope._takeAttendance = function () {
				$scope.$parent._signUpRequired.EventMetaId = $scope._evtData.EventMetaId;

				//For Tryout & Evaluation page (to execute from agenda list view)
				if ($scope.$parent._eventDetail) {
					$scope.$parent._eventDetail.EventMetaId = $scope._evtData.EventMetaId;
					$scope.$parent._eventDetail._peCallback = getTryoutPlayerList;
				}
				else {
					$scope.$parent._eventDetail = {
						EventMetaId: $scope._evtData.EventMetaId,
						_peCallback: getTryoutPlayerList
					}
				}
				$scope.$parent.showWhoAreAttending(false, false, false);
				setTimeout(function () {
					global.overlayFix('#attendaceViewModel');
				}, 500);
			};

			$scope.attendeeSliderCloseBtn = function () {
				global.slideModalShow('#attendeeSlider', '.page-header');
			};

			$scope.attendeeSliderCompExp = function () {
				$timeout(function () {
					global.slideModalMinMax('#attendeeSlider', '.page-header');
				}, 100);
			};

			//Player activity note
			$scope._playerActivityNote = {};
			var initPlayerActivityNote = function () {
				$scope._playerActivityNote = {
					ActivityName: $scope.executedActivity.ActivityName,
					PbTemplateActivityId: $scope.executedActivity.PBTemplateActivityId,
					TryoutId: tryoutID,
					Note: "",
					LastUpdatedDate: "",
					LastUpdatedBy: ""
				};
			}

			var getplayerActivityNote = function (tryoutId, pbTemplateActivityId) {
				API.get("/ProgramBuilder/GetPlayerActivityNote/" + tryoutId + "/" + pbTemplateActivityId).then(function (data) {
					initPlayerActivityNote();
					if (data.Data) {
						$scope._playerActivityNote.Note = data.Data.Note;
						$scope._playerActivityNote.LastUpdatedDate = data.Data.LastUpdatedDate;
						$scope._playerActivityNote.LastUpdatedBy = data.Data.LastUpdatedBy;
					}
				});
			}

			$scope.openPlayerActivityNoteSlider = function () {
				getplayerActivityNote(tryoutID, $scope.executedActivity.PBTemplateActivityId);
				global.slideModalShow('#PlayerActivityNoteSlider', '.page-header', 'S');
			}



			$scope.savePlayerActivityNote = function () {
				if (!$scope._playerActivityNote.TryoutId || !$scope._playerActivityNote.PbTemplateActivityId) {
					return;
				}
				var model = {
					PbTemplateActivityId: $scope._playerActivityNote.PbTemplateActivityId,
					TryoutId: $scope._playerActivityNote.TryoutId,
					Note: $scope._playerActivityNote.Note
				};
				API.post("/ProgramBuilder/PlayerActivityNoteUpdate", JSON.stringify(model)).then(function (data) {
					//close note slider
					global.slideModalShow('#PlayerActivityNoteSlider', '.page-header', 'S');
				});
			}
			//Activity Description 

			$scope.openActivityDescription = function () {
				global.slideModalShow('#ActivityDescriptionSlider', '.page-header', 'S');
			}

			//var oldVal = null;
			//var len = 0;

			//$scope.isNumberKey = function (val,Type) {
			//    console.log('val' + val);
			//    if (val) {
			//        oldVal = val;
			//    }
			//    if (val == 0 || val == '0') {
			//        oldVal = val;
			//    }
			//    if (val == null || val == 'null') {
			//        if (!len) {
			//            $scope.currentActivity[Type] = "";
			//            oldVal = "";
			//            return;
			//        }
			//    }
			//    try {
			//        len = countDecimals(val);
			//        if (!len || len > 2) {
			//            $scope.currentActivity[Type] = oldVal;
			//        }
			//    } catch (e) {
			//        $scope.currentActivity[Type] = oldVal;
			//    }
			//};

			var countDecimals = function (value) {
				if (Math.floor(value) === value) return 0;
				return value.toString().split(".")[1].length || 0;
			}

			$scope.isNumberKey = function (val, Type, dUnit) {

				var decLen = 0;
				var decUnit = 0;
				var prevVal = 0;

				prevVal = currentActivityPrev[Type];
				if (dUnit) {
					decUnit = parseInt(dUnit.substr(dUnit.length - 1));
				} else {
					decUnit = 2;
				}
				if (val) {
					decLen = countDecimals(val);
					if (decLen) {
						if (decLen <= decUnit) {
							prevVal = val;
							currentActivityPrev[Type] = val;
						} else {
							$scope.currentActivity[Type] = prevVal;
							prevVal = 0;
						}
					}
				}
			};



			//PbTemplate coach summary
			var initPbTemplateSummary = function () {
				$scope.pbTemplateSummary = {
					Strength: "",
					Weakness: "",
					ActionPlan: "",
					CoachNotes: ""
				};
			}
			initPbTemplateSummary();

			var getPbTemplateCoachSummary = function (tryoutId) {
				API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
					initPbTemplateSummary();
					if (data.Data) {
						$scope.pbTemplateSummary.Strength = data.Data.Strength;
						$scope.pbTemplateSummary.Weakness = data.Data.Weakness;
						$scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
						$scope.pbTemplateSummary.CoachNotes = data.Data.CoachNotes;
					}
				});
			}

			$scope.savePbTemplateCoachSummary = function () {
				var model = {
					TryoutId: tryoutID,
					Strength: $scope.pbTemplateSummary.Strength,
					Weakness: $scope.pbTemplateSummary.Weakness,
					ActionPlan: $scope.pbTemplateSummary.ActionPlan,
					CoachNotes: $scope.pbTemplateSummary.CoachNotes
				};
				API.post("/ProgramBuilder/PbTemplateCoachSummaryUpdate", model).then(function (data) {

				});
			}

			//Coach Note
			$scope.saveActivityNote = function (note) {
				if (!tryoutID || tryoutID === '0') {
					return;
				}

				var model = {
					TryoutId: tryoutID,
					Note: note
				};
				API.post('/ProgramBuilder/PlayerActivityGroupNoteUpdate', JSON.stringify(model)).then(function (res) {

				});
			}

			global.sliderResize();

		}]);

	module.factory('ProgramExecuteService',
		['API', 'dialogService', '$timeout', 'alertService', 'localStorageService',
			function (API, dialogService, $timeout, alertService, localStorageService) {

				var service = {};
				return service;

			}]);

})(angular.module('ProgramExecuteModule', []));