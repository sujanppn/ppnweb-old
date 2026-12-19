(function (module) {
	module.controller('ProgramPreviewCtrl', ['$scope', '$compile', 'API', '$http', '$timeout', 'FileService', 'blockUI', '$rootScope', 'localStorageService',
		function ($scope, $compile, API, $http, $timeout, FileService, blockUI, $rootScope, localStorageService) {

			$scope._tempPBSportId = 0;
			$scope._program = {};
			var _orgId = 0;
			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = parseInt(localStorage._OrgId);
			}

			//Sports
			var _sportsID = 0;
			$scope._sportsName = '';
			if (localStorage._UserType == 'Coach') {
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = localStorage._OrgSportsId;
					$scope._sportsName = localStorage._OrgSportsName;
				}
			}
			else if (localStorage._UserType == 'Player') {
				if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
					_sportsID = localStorage._SelectedSportsId;
					$scope._sportsName = localStorage._SelectedSportsName;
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


			var _media = {};

			var resetMedia = function () {
				_media = {
					videos: [],
					videoUrls: [],
					images: [],
					documents: []
				}
			};
			resetMedia();

			var initProgramModel = function () {
				$scope._program = {
					PBTemplateId: 0,
					PBTemplateName: "",
					ProgramTypeId: 0,
					Description: "",
					SportsIds: 0,
					ActivityGroupIds: [],
					PBSkillLevelId: 0,
					AgeGroupIds: 0,
					PBCategoryId: 0,
					MinimumAge: 10,
					SecurityType: "PR",
					Price: 0,
					CanMakeCopy: false,
					ActivityGroup: null,
					Notes: "",
					OrganizationId: _orgId,
					IsPublished: true,
					UseScore: false
				};
				$scope.isPBSports = false;
				$scope._tempPBSportId = 0;
			}

			initProgramModel();

			$scope._lookupP = {
				ActivityGroups: []
			};

			$scope.actListMaster = [];
			$scope.activeTab = null;
			$scope.tabs = [];

			var getLookupForActivity = function () {
				API.get('/Ddl/GetActivityInitLookups').then(function (data) {
					if (data !== null) {
						$scope._lookupA = data;
					}
				});
			};

			var getAgeLevelLookup = function () {
				API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
					$scope._lookupAgeGroups = data['AGEGROUP'];
					$scope.AgeGroupsMultiSelect = global.addItemIsCheckedAndReturnList(data["AGEGROUP"]);
				});
			};

			$scope.$on('ProgramPreview', function (event, programObj) {
				// alert('called');
				if (programObj.PBTemplateId && programObj.PBTemplateId !== '0') {
					getLookupForActivity();
					getLookupForProgram();
					getAgeLevelLookup();
					$scope._previewPrograms(programObj.PBTemplateId);
				}
				else {
					alert("Program template not found.");
				}
			});

			var getLookupForProgram = function () {
				API.get("/ProgramBuilder/GetPBInitLookups").then(function (data) {
					$scope._lookupP = data;
				});
			};

			$scope.onTabClickFromPBDetail = function (id) {
				var tabIndex = global.getMatchedIndexByObject($scope.tabs, 'ActivityGroupId', id);
				$scope.activeTab = $scope.tabs[tabIndex];

				$timeout(function () {
					$(".act-tab-detail").removeClass("current");
					$("#tabs\\_" + id).addClass("current");
				}, 10);
			};

			$scope.getMeasurementTypeById = function (id) {
				if (id) {
					return global.getMatchedPropertyByProperty($scope._lookupA.MeasurementTypes, 'Id', id, 'Value');
				}
				else {
					return '';
				}
			};

			$scope.getMeasurementUnitById = function (id) {
				if (id) {
					return global.getMatchedPropertyByProperty($scope._lookupP.MeasurementUnits, 'Id', id, 'Value');
				}
				else {
					return '';
				}
			};

			// Populate media files in view format/structure
			var populateMediaFiles = function () {
				resetMedia();

				if ($scope._activity.VideoPath && $scope._activity.VideoPath.length) {
					var videoPaths = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", false);
					var videoUrls = global.getMatchedListByProperty($scope._activity.VideoPath, "IsUrl", true);

					if (videoPaths) {
						for (var i = 0; i < videoPaths.length; i++) {
							_media.videos.push({
								name: videoPaths[i].FileName,
								extension: videoPaths[i].FileExtension,
								size: videoPaths[i].FileSizeInBytes
							});
						}
					}

					if (videoUrls) {
						for (var i = 0; i < videoUrls.length; i++) {
							_media.videoUrls.push({
								fileTitle: videoUrls[i].FileTitle,
								fileUrl: videoUrls[i].FileUrl
							});
						}
					}
				}

				if ($scope._activity.ImagePath && $scope._activity.ImagePath.length) {
					for (var i = 0; i < $scope._activity.ImagePath.length; i++) {
						_media.images.push({
							name: $scope._activity.ImagePath[i].FileName,
							extension: $scope._activity.ImagePath[i].FileExtension,
							size: $scope._activity.ImagePath[i].FileSizeInBytes
						});
					}
				}
				if ($scope._activity.InstructionFilePath && $scope._activity.InstructionFilePath.length) {
					for (var i = 0; i < $scope._activity.InstructionFilePath.length; i++) {
						_media.documents.push({
							name: $scope._activity.InstructionFilePath[i].FileName,
							extension: $scope._activity.InstructionFilePath[i].FileExtension,
							size: $scope._activity.InstructionFilePath[i].FileSizeInBytes
						});
					}
				}
			}

			//youtube player
			$scope.openVideoPlayer = function (youtubeURL) {

				if (youtubeURL && youtubeURL.indexOf("youtube.com") > -1) {
					//$scope.$broadcast('callPlayYoutubeVideoCtrl', { ProfileVideoURL: youtubeURL });
					$rootScope.urlLink(youtubeURL);
					return;
				} else {
					window.open(youtubeURL, '_blank');
					return;
				}
			};

			var _tempVideoPath = "";
			$scope.loadVideo = function (videos) {
				if (videos !== null && videos.length > 0) {
					_tempVideoPath = apiURL + "/activitybuilder/getvideo/" + videos[0].ActivityFileId + "?access_token=" + localStorage._Token;

					var videlem = document.createElement("video");
					videlem.controls = "true";
					var sourceMP4 = document.createElement("source");
					sourceMP4.type = "video/mp4";
					sourceMP4.src = _tempVideoPath;
					videlem.appendChild(sourceMP4);

					$("#videoPreview").append(videlem);

					//$('video source').prop("src", _tempVideoPath);
					//$("#videoPlayerModal").modal("show");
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

			$scope.loadOneVideo = function (activityFileId) {
				if (activityFileId > 0) {
					_tempVideoPath = apiURL + "/activitybuilder/getvideo/" + activityFileId + "?access_token=" + localStorage._Token;

					var videlem = document.createElement("video");
					videlem.controls = "true";
					var sourceMP4 = document.createElement("source");
					sourceMP4.type = "video/mp4";
					sourceMP4.src = _tempVideoPath;
					videlem.appendChild(sourceMP4);

					$("#videoPreview").append(videlem);
					//$("#videoPlayerModal").modal("show");
					global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
				}
			}

			$scope.downloadOnePDF = function (file) {
				if (file) {
					FileService.download("/activitybuilder/getfile/" + file.ActivityFileId, file.FileName);
				}
			}

			$scope.previewOneImage = function (activityFileId) {
				blockUI.start();
				$http.get(apiURL + "/activitybuilder/getimage/" + activityFileId).then(function (response) {
					if (response.status == 200) {
						$.fancybox.open({ href: "data:image/jpg;base64," + response.data.Data });
					}
					blockUI.stop();
				});
			}

			$scope._previewPrograms = function (id) {
				if (id === undefined || id === null || id === 0) {
					return;
				}
				var url = '/programbuilder/getdetails/' + id;

				if (_isParent) {
					url = '/programbuilder/getdetails/' + id + '/false' + '/' + _selectedChildUserId;
				}
				API.get(url).then(function (data) {
					//console.log(data);
					if (data !== undefined && data !== null) {
						if (data["Data"].SportsIds !== undefined && data["Data"].SportsIds !== null && data["Data"].SportsIds.length > 0) {
							$scope._tempPBSportId = data["Data"].SportsIds[0];
							$scope.isPBSports = true;
						}
						else {
							$scope._tempPBSportId = 0;
						}
						//$scope.getPBActivityGroupsBySports();

						$scope._program = data["Data"];

						// show activities json accordingly
						var pbaJson = $scope._program.ActivitiesJson;
						$scope.tabs = [];
						var tempTabs = [];
						if (pbaJson !== null && pbaJson.length > 0) {
							for (var i = 0; i < pbaJson.length; i++) {
								tempTabs.push({
									ActivityGroupId: pbaJson[i].ActivityGroupId,
									ActivityGroupName: pbaJson[i].ActivityGroupName,
									SituationCount: pbaJson[i].SituationCount,
									ActivityCount: pbaJson[i].ActivityCount,
									Situation: [],
									Duration: pbaJson[i].Duration
								});
								for (var j = 0; j < pbaJson[i].SituationCount; j++) {
									if (j < pbaJson[i].Situations.length) {
										tempTabs[i].Situation.push({
											SituationName: pbaJson[i].Situations[j].SituationName,
											Activity: []
										});
										for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
											tempTabs[i].Situation[j].Activity.push([]);
										}
										for (var k = 0; k < pbaJson[i].ActivityCount; k++) {
											if (pbaJson[i].Situations[j].Activities[k]) {
												tempTabs[i].Situation[j].Activity[pbaJson[i].Situations[j].Activities[k].DisplayOrder].push({
													PBActivityId: pbaJson[i].Situations[j].Activities[k].ActivityId,
													PBTemplateActivityId: pbaJson[i].Situations[j].Activities[k].PBTemplateActivityId,
													ActivityName: pbaJson[i].Situations[j].Activities[k].ActivityName,
													MeasurementTypeId: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId,
													MeasurementUnitId: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId,
													MeasurementTypeId2: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId2,
													MeasurementUnitId2: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId2,
													MeasurementTypeId3: pbaJson[i].Situations[j].Activities[k].MeasurementTypeId3,
													MeasurementUnitId3: pbaJson[i].Situations[j].Activities[k].MeasurementUnitId3,
													IsAccuracyRequired: pbaJson[i].Situations[j].Activities[k].IsAccuracyRequired,
													IsEvaluationRequired: pbaJson[i].Situations[j].Activities[k].IsEvaluationRequired,
													DisplayOrder: pbaJson[i].Situations[j].Activities[k].DisplayOrder,
													SuggestedDuration: pbaJson[i].Situations[j].Activities[k].ActivityDuration,
													VideoPath: pbaJson[i].Situations[j].Activities[k].VideoPath,
													ImagePath: pbaJson[i].Situations[j].Activities[k].ImagePath,
													InstructionFilePath: pbaJson[i].Situations[j].Activities[k].InstructionFilePath,
													TotalSets: pbaJson[i].Situations[j].Activities[k].TotalSets,
													TotalReps: pbaJson[i].Situations[j].Activities[k].TotalReps,
													Tempo: pbaJson[i].Situations[j].Activities[k].Tempo,
													UseSet: pbaJson[i].Situations[j].Activities[k].UseSet,
													AllowMultiRepsMeasurement: pbaJson[i].Situations[j].Activities[k].AllowMultiRepsMeasurement

												});
											}
										}
									}
								}
							}

							$scope.tabs = tempTabs;
							//getActivityInPB();
							$scope.onTabClickFromPBDetail($scope.tabs[0].ActivityGroupId);

						}

						$timeout(function () {
							global.slideModalShow("#previewPrograms", '.page-header');
						}, 10);
					}

				});
			};

			$scope.previewProgramsCloseBtn = function (e) {
				initProgramModel();
				$('#situations-container').html('');
				$scope.tabs = [];
				global.slideModalShow('#previewPrograms', '.page-header');
				$('#previewPrograms.popupSlide').removeAttr('size');
			};

			$scope.previewProgramsCompExp = function () {
				global.slideModalMinMax('#previewPrograms', '.page-header');
			};

			/* for video slider*/
			$scope.programBuilderVideoCloseBtn = function (e) {
				global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
				$('#videoPreview video').detach();
				$('#programBuilderVideo.popupSlide').removeAttr('size');
			};

			$scope.programBuilderVideoCompExp = function () {
				global.slideModalMinMax('#programBuilderVideo', '.page-header');
			};

			$('#addProgramsBody').scroll(function () {
				var activiterWrapOffset = $('.activiterWrapDragSec').offset().top;
				var popupSlideOffset = $('.popupSlide').offset().top;
				var offsetDiff = activiterWrapOffset - popupSlideOffset;

				if (offsetDiff <= -100) {
					$('#activitiesFixed').addClass('makePositionFixed');

					if ($('#addProgramsCompExp i').hasClass('fa-expand')) {
						$('.makePositionFixed').css({ 'top': '106px' });
					} else {
						$('.makePositionFixed').css({ 'top': '50px' });
					}
				} else {
					$('#activitiesFixed').removeClass('makePositionFixed');
				}
			});

			global.sliderResize();

		}]);

})(angular.module('ProgramBuilderModule'));