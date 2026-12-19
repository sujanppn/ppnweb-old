(function (module) {

	module.controller('ActivityPreviewCtrl', ['$scope', 'API', '$timeout', 'FileService', 'blockUI', '$http', '$rootScope',
		function ($scope, API, $timeout, FileService, blockUI, $http, $rootScope) {

			$scope._activity = {};
			$scope._tempActivitySportId = 0;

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

			$scope.$on('ActivityPreview', function (event, ptActivityId, activityId) {
				if (ptActivityId) {
					$scope._previewActivity(ptActivityId, activityId);
				}
			});

			$rootScope.rs_ActivityPreview = function (ptActivityId, activityId) {
				if (ptActivityId) {
					$scope._previewActivity(ptActivityId, activityId);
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

			$scope._previewActivity = function (ptActivityId, acitivityId) {

				if (ptActivityId) {
					//API.get('/activitybuilder/getdetails/' + acitivityId).then(function (data) {
					API.get('/activitybuilder/ProgramTemplateActivityGetDetails/' + ptActivityId).then(function (data) {
						//console.log(data);
						if (data && data.Data) {

							$scope._tempActivitySportId = 0;
							if (data["Data"].ActivitySportIds && data["Data"].ActivitySportIds.length > 0) {
								$scope._tempActivitySportId = data["Data"].ActivitySportIds[0];
							}

							data["Data"].ActivityAgeGroupIds = (data["Data"].ActivityAgeGroupIds === null) ? [] : data["Data"].ActivityAgeGroupIds;

							$scope._activity = data["Data"];
							populateMediaFiles();

							$timeout(function () {
								global.slideModalShow("#previewActivity", '.page-header', '', { 'z-index': '10099' });
							}, 200);
						}

					});
				}
			};

			//youtube player
			$scope.openVideoPlayer = function (youtubeURL) {
				//  alert('ActivityPreviewCtrl');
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
					//$("#programBuilderVideo").modal("show");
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

			/* for video slider*/
			$scope.programBuilderVideoCloseBtn = function (e) {
				global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
				$('#videoPreview video').detach();
				$('#programBuilderVideo.popupSlide').removeAttr('size');
			};

			$scope.programBuilderVideoCompExp = function () {
				global.slideModalMinMax('#programBuilderVideo', '.page-header');
			};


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

			$scope.previewActivityCloseBtn = function (e) {
				global.slideModalShow('#previewActivity', '.page-header');
				$('#previewActivity.popupSlide').removeAttr('size');
			};

			$scope.previewActivityCompExp = function () {
				global.slideModalMinMax('#previewActivity', '.page-header');
			};

			global.sliderResize();

		}]);
})(angular.module('ProgramBuilderModule'));