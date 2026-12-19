
(function (module) {

	module.controller('HitterHandicapCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', 'inform', 'blockUI', '$timeout', '$window', '$location', 'localStorageService', '$rootScope', '$compile', '$http', '$filter',
		function ($scope, API, FileReaderJS, $upload, inform, blockUI, $timeout, $window, $location, localStorageService, $rootScope, $compile, $http, $filter) {


			var date = new Date();
			var retakeDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();
			var _userType = localStorage['_UserType'];
			$scope.addPlayer = {};
			$scope._evtData = {};


			var init = function () {
				$scope._eventDtl = {
					EventHHTitle: '',
					EventHHDate: '',
					EventMetaId: 0
				};
			};
			init();
			var _orgId = 0;
			if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
				_orgId = localStorage['_OrgId'];
			}

			$scope._userId = localStorage['_UserId'];
			$scope._userType = localStorage['_UserType'];
			var downloadBlockUI = blockUI.instances.get('downloadBlockUI');
			$scope.ShowDateInputFlag = false;

			var valueStorage = localStorage._IsPrintCalled;
			if (isPrint) {
				localStorage._IsPrintCalled = true;
			}

			$scope.EventFee = 0;

			$scope.HitterHandiCapModel = {
				HitterRound: 1,
				SerialNo: 1,
				EditRetakeNo: 0,
				Score: 0,
				RetakeId: null,
				BulkRetakeId: null,
				RetakeDate: retakeDate,
				EnableRetake: false
			};

			

			$scope.BulkModel = {
				HitterRound: 1,
				SerialNo: 1,
				EditRetakeNo: 0,
				Score: 0,
				RetakeId: null,
				RetakeDate: retakeDate,
				EnableRetake: false
			};


			$scope.bulkUpdateArray = [];
			var createBulkArray = function () {
				$scope.bulkUpdateArray = [];
				for (var i = 1; i <= 3; i++) {
					for (var j = 1; j <= 10; j++) {
						$scope.bulkUpdateArray.push({ HitterRound: i, SerialNo: j, Score: 0 });
					}
				}
			};
			createBulkArray();
			var callBackAfterAddPlayer = function () {
				getPlayerList();
			};

			$scope.HitterHandicapPlayerList = [];
			var getPlayerList = function () {
				var model = {
					EventMetaId: $scope._eventDtl.EventMetaId,
					PageNumber: null,
					ShowAll: true,
					PageSize: null,
					Field: '',
					Dir: ''
				};
				API.getWithParams("/HitterHandicap/HitterHandicapPlayerListGet", model).then(function (data) {
					$scope.HitterHandicapPlayerList = data["Data"]["HHPlayerList"];
					$scope.HHRetakeEnable = data["Data"]["ReTakeDate"];
					if ($scope.HitterHandicapPlayerList.length > 0) {
						$scope.loadHitterHandicapPlayerData($scope.HitterHandicapPlayerList[0].UserId);
					}
				});
			};


			$scope._getPlayerHHListSlider = function () {
				$scope.addPlayer.Name = "";
				var data = {};
				data.EventFee = $scope.EventFee;
				data.EventMetaId = $scope._eventDtl.EventMetaId;
				data.IsSingUpRequred = $scope.IsSignUpRequired;
				data.EventType = "HH";
				$scope.$broadcast('openPlayersListSlider', data, callBackAfterAddPlayer);
			};


			$scope.printDiv = function (printtable) {

				if (_userType == 'Coach') {
					window.open(baseURL + '/admin-c#/HHperplayerprint?'
						+ 'eventMetaId=' + $scope._eventDtl.EventMetaId
						+ '&userId=' + $scope.PlayerUserId
						, '_blank');
				} else {
					window.open(baseURL + '/user-p#/HHperplayerprint?'
						+ 'eventMetaId=' + $scope._eventDtl.EventMetaId
						+ '&userId=' + $scope.PlayerUserId
						, '_blank');
				}
			};


			$scope.HHRoundGrandTotal = function (take) {
				var total = 0;
				for (var i = 0; i < $scope.HitterHandicapSummary.length; i++) {
					var summary = $scope.HitterHandicapSummary[i];
					if (parseInt(summary.RetakeNo) === parseInt(take)) {
						total += summary.TotalScore;
					}
				}
				return total;
			};

			$scope.HHRoundImprovementTotal = function (take) {
				var total = 0;
				var count = 0;
				for (var i = 0; i < $scope.HitterHandicapSummary.length; i++) {
					var summary = $scope.HitterHandicapSummary[i];
					if (parseInt(summary.RetakeNo) === parseInt(take)) {
						count += 1;
						total += summary.Improvement;
					}
				}
				if (count === 3) {
					$scope.MPHPerSwing = parseFloat(total / 30).toFixed(2);
				}
				else {
					return "N/A";
				}
				return total;
			};


			$scope.HHRoundGrandAverage = function (take) {
				var total = 0;
				var count = 0;
				for (var i = 0; i < $scope.HitterHandicapSummary.length; i++) {
					var summary = $scope.HitterHandicapSummary[i];
					if (parseInt(summary.RetakeNo) === parseInt(take)) {
						count += 1;
						total += summary.HitterHandicap;
					}

				}
				if (count === 3) {
					return parseFloat((total / 3)).toFixed(2);
				}
				else {
					return "N/A";
				}
			};

			$scope.logActivityData = function () {
				if ($scope.HitterHandiCapModel.Score > 125) {
					alert("Velocity should be less then or equal to 125");
					return;
				}
				var model = {
					EventMetaId: $scope._eventDtl.EventMetaId,
					UserId: $scope.PlayerUserId,
					HitterRound: $scope.HitterHandiCapModel.HitterRound,
					SerialNo: $scope.HitterHandiCapModel.SerialNo,
					RetakeId: $scope.HitterHandiCapModel.RetakeId,
					Score: $scope.HitterHandiCapModel.Score
				};

				API.post("/HitterHandicap/SingleDataSave", model).then(function (data) {
				});

				setTimeout(function () {
					$scope.loadHitterHandicapPlayerData($scope.PlayerUserId);
				}, 500);
			};


			$scope.SaveBulkData = function () {
				var model = {
					EventMetaId: $scope._eventDtl.EventMetaId,
					UserId: $scope.PlayerUserId,
					RetakeId: $scope.HitterHandiCapModel.RetakeId,
					HHScoreEntryModelList: $scope.bulkUpdateArray
				};
				API.post("/HitterHandicap/HitterHandicapBulkUpdate", model).then(function (data) {
				});

				setTimeout(function () {
					$scope.loadHitterHandicapPlayerData($scope.PlayerUserId);
				}, 500);
			};

			$scope.showDateInput = function (event) {
				if (event.checked) {
					$scope.ShowDateInputFlag = true;
				} else {
					$scope.ShowDateInputFlag = false;

				}
			};

			$scope.SaveReTakeDate = function () {
				var model = {
					EventMetaId: $scope._eventDtl.EventMetaId,
					RetakeDate: $scope.HitterHandiCapModel.RetakeDate
				};
				API.post("/HitterHandicap/HitterHandicapRetakeSave", model).then(function (data) {
					$scope.hitterHandicapSliderCloseBtn();
				});
			};

			$scope.excelReportDownload = function (eventMetaId, userId, playerName) {
				var filename = playerName + "_HHReport" + ".xlsx";
				downloadBlockUI.start('downloading....');
				$http({
					method: 'GET',
					cache: false,
					url: apiURL + "/HitterHandicap/DownloadExcel",
					params: {
						EventMetaId: eventMetaId,
						UserId: userId,
						IncludeProfile: true
					},
					responseType: 'arraybuffer',
					headers: {
						'Content-Type': 'application/json; charset=utf-8'
					}

				}).success(function (data, status) {
					var contentType = 'application/octet-stream';
					var success = false;
					try {

						var blob = new Blob([data], { type: contentType });
						if (navigator.msSaveBlob)
							navigator.msSaveBlob(blob, filename);
						else {
							// Try using other saveBlob implementations, if available
							var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
							if (saveBlob === undefined) throw "Not supported";
							saveBlob(blob, filename);
						}
						downloadBlockUI.stop();
						success = true;
					} catch (ex) {
						// console.log("Method failed with the following exception:");
						// console.log(ex);
						downloadBlockUI.stop();
					}

					if (!success) {
						var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
						if (urlCreator) {
							// Try to use a download link
							var link = document.createElement('a');
							if ('download' in link) {
								// Try to simulate a click
								try {
									// Prepare a  URL
									var blob = new Blob([data], { type: contentType });
									var url = urlCreator.createObjectURL(blob);
									link.setAttribute('href', url);
									// Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
									link.setAttribute("download", filename);
									// Simulate clicking the download link
									var event = document.createEvent('MouseEvents');
									event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
									link.dispatchEvent(event);
									success = true;
									downloadBlockUI.stop();

								} catch (ex) {
									console.log("Download link method with simulated click failed with the following exception:");
									console.log(ex);
									downloadBlockUI.stop();
								}
							}

							if (!success) {
								// Fallback to window.location method
								try {
									// Use application/octet-stream when using window.location to force download                        
									var blob = new Blob([data], { type: "application/octet-stream" });
									var url = urlCreator.createObjectURL(blob);
									window.location = url;
									success = true;
									downloadBlockUI.stop();
								} catch (ex) {
									console.log("Download link method with window.location failed with the following exception:");
									console.log(ex);
									downloadBlockUI.stop();
								}
							}

						}
					}
					if (!success) {
						// Fallback to window.open method
						console.log("No methods worked for saving the arraybuffer, using last resort window.open");
						window.open(baseURL, '_blank', '');
						downloadBlockUI.stop();
					}

				}).error(function (data, status) {
					console.log("Request failed with status: " + status);
					downloadBlockUI.stop();

				});
			};


			$scope.ReTakeNoChange = function (retakeNo) {

				var ifany = false;
				createBulkArray();
				$scope.CreateBulkItem(retakeNo);

				if (retakeNo && retakeNo > 0) {

					if ($scope.ReTakeDateHHEnable && $scope.ReTakeDateHHEnable.LatestRetakeNo === retakeNo) {
						$scope.HitterHandiCapModel.RetakeId = $scope.ReTakeDateHHEnable.LatestRetakeId;
						return;
					}
					//Not Required for now but to handel multiple retake case.
					for (var i = 0; i < $scope.HitterHandicapSummary.length; i++) {
						if ($scope.HitterHandicapSummary[i].RetakeNo === retakeNo) {
							$scope.HitterHandiCapModel.RetakeId = $scope.HitterHandicapSummary[i].RetakeId;
						}
					}
					return;
				}
				else {
					$scope.HitterHandiCapModel.RetakeId = 0;
					return;
				}
			};

			$scope.GetScoreFromArrayIndex = function (array, index) {
				var data = $filter('filter')(array, { SerialNo: index });
				if (data && data[0])
					return data[0].Score;
				return "";
			};

			$scope.CreateBulkItem = function (retakeNo) {
				$scope.BulkModelArray = [];
				$scope.filterBulkHandicapDetails = [];

				$scope.filterBulkHandicapDetails = $filter('filter')($scope.PlayerHitterHandicapDetails, { RetakeNo: retakeNo });

				if ($scope.filterBulkHandicapDetails.length > 0) {
					for (var i = 0; i < $scope.bulkUpdateArray.length; i++) {

						var data = $filter('filter')($scope.filterBulkHandicapDetails, { HitterRound: $scope.bulkUpdateArray[i].HitterRound, SerialNo: $scope.bulkUpdateArray[i].SerialNo });
						if (data && data.length > 0) {
							$scope.bulkUpdateArray[i].HitterRound = data[0].HitterRound;
							$scope.bulkUpdateArray[i].SerialNo = data[0].SerialNo;
							$scope.bulkUpdateArray[i].Score = data[0].Score;
						}
					}
				}
			};


			$scope.loadHitterHandicapPlayerData = function (playerId) {
				$scope.ImprovementHH = "N/A";
				$scope.MPHPerSwing = "N/A";
				$scope.HHRoundImprovement = "N/A";

				$scope.PlayerUserId = playerId;
				$scope.RetakeNoList = [];
				createBulkArray();

				var filterOptions = {
					EventMetaId: $scope._eventDtl.EventMetaId,
					UserId: playerId,
					IncludeProfile: true
				};

				API.getWithParams("/HitterHandicap/HitterHandicapGet", filterOptions).then(function (data) {
					$scope.PlayerHitterHandicapDetails = data["Data"]["Round"];
					$scope.HitterHandicapSummary = data["Data"]["Summary"];
					$scope.ReTakeDateHHEnable = data["Data"]["ReTakeDateModel"];

					$scope.PlayerInfoDetail = data["Data"]["Profile"];

					var listmax = $scope.ReTakeDateHHEnable.LatestRetakeNo;


					for (var i = 0; i < $scope.HitterHandicapSummary.length; i++) {
						if ($scope.HitterHandicapSummary[i].RetakeNo === listmax) {
							if (listmax > 0) {
								$scope.ImprovementHH = $scope.HHRoundImprovementTotal(listmax);
								if ($scope.HHRoundGrandAverage(listmax - 1) !== "N/A") {
									$scope.HHRoundImprovement = parseFloat($scope.HHRoundGrandAverage(listmax - 1) - $scope.HHRoundGrandAverage(listmax)).toFixed(2);
								} else {
									$scope.HHRoundImprovement = "N/A";
								}

							}
							else {
								$scope.ImprovementHH = "N/A";
								$scope.MPHPerSwing = "N/A";
								$scope.HHRoundImprovement = "N/A";
							}
						}
						else {
							$scope.ImprovementHH = "N/A";
							$scope.MPHPerSwing = "N/A";
							$scope.HHRoundImprovement = "N/A";
						}
					}


					$scope.CreateBulkItem($scope.ReTakeDateHHEnable.LatestRetakeNo);

					$scope.RetakeNoList.push({ RetakeNo: 0, value: "Default" });
					for (var i = 1; i <= listmax; i++) {
						var str = "Retake " + i;
						$scope.RetakeNoList.push({ RetakeNo: i, value: str });
					}
					$scope.HitterHandiCapModel.EditRetakeNo = listmax;

					if ($scope.ReTakeDateHHEnable && $scope.ReTakeDateHHEnable.LatestRetakeId > 0) {
						$scope.HitterHandiCapModel.RetakeId = $scope.ReTakeDateHHEnable.LatestRetakeId;
					} else {
						$scope.HitterHandiCapModel.RetakeId = 0;
					}

					$scope.LastRoundData = data["Data"]["Round"][$scope.PlayerHitterHandicapDetails.length - 1];
					if ($scope.LastRoundData) {
						if ($scope.LastRoundData.SerialNo < 10) {
							$scope.HitterHandiCapModel.HitterRound = $scope.LastRoundData.HitterRound;
							$scope.HitterHandiCapModel.SerialNo = $scope.LastRoundData.SerialNo + 1;

						}
						else if ($scope.LastRoundData.HitterRound < 3) {
							$scope.HitterHandiCapModel.HitterRound = $scope.LastRoundData.HitterRound + 1;
							$scope.HitterHandiCapModel.SerialNo = 1;
						}
						else if ($scope.ReTakeDateHHEnable && $scope.ReTakeDateHHEnable.LatestRetakeNo !== $scope.LastRoundData.RetakeNo) {
							$scope.HitterHandiCapModel.HitterRound = 1;
							$scope.HitterHandiCapModel.SerialNo = 1;
						}
						else {
							$scope.HitterHandiCapModel.HitterRound = $scope.LastRoundData.HitterRound;
							$scope.HitterHandiCapModel.SerialNo = $scope.LastRoundData.SerialNo;
						}
					}
					else {
						$scope.HitterHandiCapModel.HitterRound = 1;
						$scope.HitterHandiCapModel.SerialNo = 1;
					}

					if (isPrint) {
						if (!valueStorage || valueStorage !== 'true' && valueStorage !== true) {
							setTimeout(function () {
								window.print();
								setTimeout(window.close, 100);
								localStorage._IsPrintCalled = false;
							}, 3000);
						}
					}
				});
			};

			var urlData = $location.search();
			if (window.location.href.indexOf('HHperplayerprint') > -1) {
				if (urlData) {
					var isPrint = true;
					$scope._eventDtl.EventMetaId = urlData.eventMetaId;
					playerUserId = urlData.userId;
				}
				$scope.loadHitterHandicapPlayerData(playerUserId);
			}


			$scope.$on('openHitterHandicapPage', function (event, data) {
				init();
				$scope.HitterHandiCapModel.EnableRetake = false;
				$scope._eventDtl.EventMetaId = data.EventMetaId;
				$scope._eventDtl.EventHHTitle = data.Title;
				$scope._eventDtl.EventHHDate = data.TryoutDate;
				$scope.EventFee = data.FeeAmount;
				$scope.IsSignUpRequired = data.IsSingUpRequred;
				getPlayerList();
				$scope.OpenHitterHandicapPageSlider();
			});

			$scope.$on('openHitterHandicapPagePlayer', function (event, data) {
				init();
				$scope.HitterHandiCapModel.EnableRetake = false;
				$scope._eventDtl.EventMetaId = data.EventMetaId;
				$scope._eventDtl.EventHHTitle = data.Title;
				$scope._eventDtl.EventHHDate = data.TryoutDate;
				$scope.EventFee = data.FeeAmount;
				$scope.IsSignUpRequired = data.IsSingUpRequred;
				$scope.loadHitterHandicapPlayerData($scope._userId);
				$scope.OpenHitterHandicapPlayerPageSlider();
			});

			$scope.$on('OpenHHRptPlayerSlider', function (event, data) {
				init();
				$scope._eventDtl.EventMetaId = data.EventMetaId;
				playerUserId = data.PlayerId;
				$scope.loadHitterHandicapPlayerData(playerUserId);
				global.slideModalShow('#HHRptPlayerPrint', '.page-header', 'L');
			});

			var url = '';
			$scope.$on('PrintPlayerRpt', function (event, data) {
				init();
				$scope._eventDtl.EventMetaId = data.EventMetaId;
				playerUserId = data.UserId;

				if (_userType == 'Coach') {
					url = '/admin-c#/HHperplayerprint?';
				} else {
					url = '/user-p#/HHperplayerprint?';
				}
				window.open(baseURL + url
					+ 'eventMetaId=' + $scope._eventDtl.EventMetaId
					+ '&userId=' + playerUserId
					, '_blank');
			});


			$scope.OpenHitterHandicapPlayerPageSlider = function () {
				global.slideModalShow('#hitterHandicapPlayerSlider', '.page-header', 'F');
			};

			$scope.OpenHitterHandicapPageSlider = function () {

				global.slideModalShow('#hitterHandicapSlider', '.page-header', 'F');
			};
			$scope.hitterHandicapSliderCloseBtn = function () {
				global.slideModalShow('#hitterHandicapSlider', '.page-header', 'F');
			};

			$scope.hitterHandicapPlayerSliderCloseBtn = function () {
				global.slideModalShow('#hitterHandicapPlayerSlider', '.page-header', 'F');
			};

			$scope.addPlayerInHHSliderCompExp = function () {

				global.slideModalShow('#addPlayerInHHSlider', '.page-header', 'F');
			};
			$scope.addPlayerInHHSliderCloseBtn = function () {
				global.slideModalShow('#addPlayerInHHSlider', '.page-header', 'M');
			};
		}]);

})(angular.module('HitterHandicapModule', []));