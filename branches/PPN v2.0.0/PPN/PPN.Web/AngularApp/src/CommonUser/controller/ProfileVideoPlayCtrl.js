(function (module) {

	module.controller('ProfileVideoPlayCtrl', ['$scope', 'API', '$compile', '$rootScope',
		function ($scope, API, $compile, $rootScope) {
			var _orgId = 0;
			if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
				_orgId = localStorage['_OrgId'];
			}
			var _currentUserId = 0;
			var _sportsID = 0;
			$scope._sportsName = '';
			if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
				_sportsID = localStorage['_SelectedSportsId'];
				$scope._sportsName = localStorage['_SelectedSportsName'];
			}

			if (localStorage._UserType === 'Coach') {
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = parseInt(localStorage._OrgSportsId);
					$scope._sportsName = localStorage._OrgSportsName;
				}
			}

			$scope.isPlayIndex = false;
			$scope.playIndex = 0;
			$scope.playFrom = "";

			$scope.isPrevDisabled = false;
			$scope.isNextDisabled = false;

			$scope.reloadPlayListFromPlayerProfile = false;
			var currentPlayIndex = 0;
			$scope.videoListWithThumb = [];

			$scope.videoCategory = {
				CategoryId: 0,
				VideoCategoryList: [],
				CurrentPageNo: 1,
				PageSize: 10
			};

			initVideoCategory = function () {
				$scope.videoCategory = {
					CategoryId: 0,
					VideoCategoryList: [],
					CurrentPageNo: 1,
					PageSize: 6,
					Pagination: {},
					SearchText: ''
				};
			};
			var getVideoCategory = function (value) {
				var sendToObj = {};
				sendToObj.OrgId = _orgId;
				sendToObj.SportId = _sportsID;
				API.getWithParams('/Library/GetVideoCategory', sendToObj).then(function (data) {
					$scope.videoCategory.VideoCategoryList = (data && data.Data) ? data.Data : [];
					var modl =
					{
						"FileCategoryId": -1,
						"FileCategoryName": "All Types",
						"LookupName": "all types"
					};
					$scope.videoCategory.VideoCategoryList.push(modl);
					$scope.videoCategory.CategoryId = (value > 0) ? value : -1;
				}, function (err) {
				});
			};

			var refreshNextPrevButton = function () {

				if ($scope.videoCategory.CurrentPageNo === 1) {
					$scope.isPrevDisabled = true;
				} else {
					$scope.isPrevDisabled = false;
				}

				if ($scope.videoCategory.Pagination.TotalPages === $scope.videoCategory.CurrentPageNo) {
					$scope.isNextDisabled = true;
				} else {
					$scope.isNextDisabled = false;
				}
			};


			$scope.getVideoUrlList = function () {

				var sendToObj = {
					UserId: 0,
					OrgId: 0,
					SportsId: _sportsID,
					PageNumber: $scope.videoCategory.CurrentPageNo,
					PageSize: 6,
					ShowAll: false,
					SearchText: $scope.videoCategory.SearchText,
					FileCategoryId: ($scope.videoCategory.CategoryId === -1 || !$scope.videoCategory.CategoryId) ? 0 : $scope.videoCategory.CategoryId
				};

				if (localStorage._UserType === "Parent") {
					sendToObj.UserId = localStorage._SelectedChlidUserId;
				}

				API.getWithParams("/Library/GetUserProfileVideosV2", sendToObj).then(function (data) {
					$scope.listOfURL = data['Data'];
					$scope.videoListWithThumb = data['Data'];
					$scope.videoCategory.Pagination = data['Pagination'];
					function set2(yurl, index) {
						if (yurl && yurl.indexOf('youtube.com') > -1) {
							var name = '';
							var url = '';
							name = 'v';
							url = yurl;
							name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
							var regex = new RegExp("[\\?&]" + name + "=([^&#]*)");
							var results = regex.exec(url);
							var thumb = results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));
							url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
							$scope.videoListWithThumb[index].ThumbImg = url;
							$scope.$apply();
							return url;
						}
					}
					function async(set2, fileUrl, index, callback) {
						setTimeout(function () {
							var timg = set2(fileUrl, index);
							callback(timg);
						}, 500);
					};
					if ($scope.videoListWithThumb && $scope.videoListWithThumb.length > 0) {
						for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
							async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
								// console.log('call back');
								//if ($scope.videoListWithThumb[i].IsPrimary && $scope.videoListWithThumb[i].IsPrimary == true) {
								//    $scope.playIndex = i;
								//} else {
								//    $scope.playIndex = 0;
								//}
							});
						}
					}

					if ($scope.reloadPlayListFromPlayerProfile) {
						$scope.playVideoInSlider($scope.listOfURL[0], 0);
					}

					refreshNextPrevButton();
				});
			};

			$scope.UploadProfileVideoFromPlay = function () {
				$scope.$parent.UploadProfileVideo();
			};

			var isSliderOpend = false;

			$scope.getVideoUrlListByUserId = function (userId, isSliderOpenedCheck) {
				if (isSliderOpenedCheck) {
					isSliderOpend = true;
				} else {
					isSliderOpend = false;
				}

				_currentUserId = userId;
				$scope.listOfURL = [];
				var sendToObj = {
					UserId: userId,
					OrgId: _orgId,
					SportsId: _sportsID,
					PageNumber: $scope.videoCategory.CurrentPageNo,
					PageSize: 5,
					ShowAll: false,
					SearchText: $scope.videoCategory.SearchText,
					FileCategoryId: ($scope.videoCategory.CategoryId === -1 || !$scope.videoCategory.CategoryId) ? 0 : $scope.videoCategory.CategoryId
                };
                API.getWithParams("/Library/GetUserProfileVideosV2", sendToObj, { ShowLoader: true }).then(function (data) {
                    if (!(data['Data'].length > 0) && isSliderOpend) {
                        $scope.videoCategory.CurrentPageNo = 1;
                        $scope.getVideoUrlListByUserId(_currentUserId, true);
                        return;
                    }
                    $scope.listOfURL = data['Data'];
                    $scope.videoListWithThumb = data['Data'];
                    $scope.videoCategory.Pagination = data['Pagination'];

                    function set2(yurl, index) {
                        if (yurl && yurl.indexOf('youtube.com') > -1) {
                            var name = '';
                            var url = '';
                            name = 'v';
                            url = yurl;
                            name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
                            var regex = new RegExp("[\\?&]" + name + "=([^&#]*)");
                            var results = regex.exec(url);
                            var thumb = results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));
                            url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
                            $scope.videoListWithThumb[index].ThumbImg = url;
                            $scope.$apply();
                            return url;
                        }
                    }
                    function async(set2, fileUrl, index, callback) {
                        setTimeout(function () {
                            var timg = set2(fileUrl, index);
                            callback(timg);
                        }, 500);
                    }
                    for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
                        async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
                        });
                    }

                    if (!isSliderOpend) {
                        if ($scope.isPlayIndex) {
                            $scope.openPlayVideoSlider($scope.listOfURL[$scope.playIndex], $scope.playIndex);
                        } else {
                            $scope.openPlayVideoSlider($scope.listOfURL[0], 0);
                        }
                    }
                    refreshNextPrevButton();
                });
            };


            var _currentGuid = 0;
            var _currentSportsId = 0;
			
			$scope.getVideoUrlListByUserGuId = function (userGuId, sportsId, isSliderOpenedCheck) {
				if (isSliderOpenedCheck) {
					isSliderOpend = true;
				} else {
					isSliderOpend = false;
				}
                _currentGuid = userGuId;
                _currentSportsId = sportsId;

                $scope.listOfURL = [];
                $scope.videoListWithThumb = [];

                var sendToObj = {
                    UserId: 0,
                    OrgId: 0,
                    SportsId: sportsId,
                    PageNumber: $scope.videoCategory.CurrentPageNo,
                    PageSize: 6,
                    ShowAll: false,
                    SearchText: $scope.videoCategory.SearchText,
                    FileCategoryId: ($scope.videoCategory.CategoryId == -1 || !$scope.videoCategory.CategoryId) ? 0 : $scope.videoCategory.CategoryId,
                    Guid: userGuId
                };

                API.getWithParams("/Library/GetUserProfileVideosByGuidV2", sendToObj, { ShowLoader: true }).then(function (data) {

                    $scope.listOfURL = data['Data'];
                    angular.forEach(data['Data'], function (item, key) {
                        $scope.videoListWithThumb.push(item);
                    });
                    $scope.videoCategory.Pagination = data['Pagination'];

                    function set2(yurl, index) {
                        if (yurl && yurl.indexOf('youtube.com') > -1) {
                            var name = '';
                            var url = '';
                            name = 'v';
                            url = yurl;
                            name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
                            var regex = new RegExp("[\\?&]" + name + "=([^&#]*)");
                            var results = regex.exec(url);
                            var thumb = results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));
                            url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
                            $scope.videoListWithThumb[index].ThumbImg = url;
                            $scope.$apply();
                            return url;
                        }
                    }
                    function async(set2, fileUrl, index, callback) {
                        setTimeout(function () {
                            var timg = set2(fileUrl, index);
                            callback(timg);
                        }, 500);
                    }
                    for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
                        async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
                        });
                    }
                    if (isSliderOpend === false) {
                        if ($scope.isPlayIndex) {
                            $scope.openPlayVideoSlider($scope.listOfURL[$scope.playIndex], $scope.playIndex);
                        } else {
                            $scope.openPlayVideoSlider($scope.listOfURL[0], 0);
                        }
                    }
                    refreshNextPrevButton();
                });
            };

            $scope.$on('playProfileVideo', function (event, args) {
                $scope.playFrom = "PlayerSide";
                initVideoCategory();
                $scope.videoCategory.CategoryId = args.VideoCategoryId > 0 ? args.VideoCategoryId : -1;
                getVideoCategory(args.VideoCategoryId);

                $scope.getVideoUrlList();

                if (args && args.Item && args !== null && args != undefined && args !== 'undefined' && args !== '') {
                    $scope.openPlayVideoSlider(args.Item, args.index);
                } else {
                    $scope.openPlayVideoSlider($scope.listOfURL[0], 0);
                }
                if ($scope.$parent.isShowAddButton) {
                    $scope.isShowAddButton = true;
                }
                else {
                    $scope.isShowAddButton = false;
                }
            });

            $scope.$on('playProfileVideoByUserId', function (event, args) {
                initVideoCategory();
                $scope.videoCategory.CategoryId = (args.VideoCategoryId > 0) ? args.VideoCategoryId : -1;
                getVideoCategory(args.VideoCategoryId);
                $scope.currentPlayVideoTitle = "";
                $scope.description = "";
                if (args && args.PlayIndex >= 0) {
                    $scope.isPlayIndex = true;
                    $scope.playIndex = args.PlayIndex;
                }
                $scope.getVideoUrlListByUserId(args.UserId);
            });

            $scope.$on('playProfileVideoByUserGuId', function (event, args) {
                $scope.playFrom = "OuterPublicProfile";
                initVideoCategory();
                $scope.videoCategory.CategoryId = (args.VideoCategoryId > 0) ? args.VideoCategoryId : -1;
                getVideoCategory(args.VideoCategoryId);

                $scope.currentPlayVideoTitle = "";
                $scope.description = "";

                if (args && args.PlayIndex >= 0) {
                    $scope.isPlayIndex = true;
                    $scope.playIndex = args.PlayIndex;
                }
                $scope.getVideoUrlListByUserGuId(args.UserGuidId, args.SportsId);
            });

            $scope.playVideoInSlider = function (item, index) {
                var noPreview = ' <div style="width: 100%; height: 100%; color: #fff; line-height: 410px;"><h3 class="inline-block">No preview available !</h3></div>';
                currentPlayIndex = index;
                if (item && item.IsUrl) {
                    if (item.FileUrl && item.FileUrl.indexOf("youtube.com") > -1) {

                        $scope.isUploadVideo = false;
                        $scope.isYoutubeUrlVideo = true;
                        $("#playVideoPreviewId").html("");
                        $scope.VideoUrlYoutube = item.FileUrl;
                        var videHtml = '<youtube-video video-url="VideoUrlYoutube" player-vars="playerVars"></youtube-video>';
                        var element = $('#playVideoPreviewIdURL').html('').append(videHtml);
                        $compile(element.contents())($scope);
                        $scope.playerVars = {
                            autoplay: 1
                        };
                    } else {
                        window.open(item.FileUrl, '_blank');
                        $('#playVideoPreviewIdURL').html("").append(noPreview);
                        $("#playVideoPreviewId").html("").append(noPreview);
                        //open in new tab
                    }
                } else {
                    if (item && item.FilePath && item.FilePath != '') {
                        $scope.isUploadVideo = true;
                        $scope.isYoutubeUrlVideo = false;
                        $('#playVideoPreviewIdURL').html("");
                        $("#playVideoPreviewId").html("");
                        var videlem;
                        var sourceMP4;
                        var _tempVideoPath = "";
                        _tempVideoPath = apiURL + "/Library/PlayVideo/" + item.FileGuid + "?access_token=" + localStorage._Token + "&t=" + (new Date()).getMilliseconds();
                        videlem = document.createElement("video");
                        videlem.controls = "true";
                        videlem.autoplay = "true";
                        sourceMP4 = document.createElement("source");
                        sourceMP4.type = "video/mp4";
                        sourceMP4.src = _tempVideoPath;
                        videlem.appendChild(sourceMP4);
                        $("#playVideoPreviewId").append(videlem);
                    } else {
                        $('#playVideoPreviewIdURL').html("").append(noPreview);
                        $("#playVideoPreviewId").html("").append(noPreview);
                    }
                }
                if (item) {
                    $scope.currentPlayVideoTitle = item.FileTitle;
                    $scope.description = item.Description;
                }
            };
            $scope.openPlayVideoSlider = function (item, index) {
                $scope.playVideoInSlider(item, index);
                global.slideModalShow('#ProfileVideoPlaySlider', '.page-header', 'F');
                setTimeout(function () {
                    var winHeight = $(window).height();
                    $('.inner-video-thumbnail-list-wrapper').css({ 'max-height': winHeight - 142 });

                }, 1000);
            };
            $scope.ProfileVideoPlaySliderCloseBtn = function () {
                $scope.playIndex = 0;
                $("#playVideoPreviewId").html("");
                $('#playVideoPreviewIdURL').html("");
                global.slideModalShow('#ProfileVideoPlaySlider', '.page-header', 'S');
            };
            $scope.previousPlay = function () {
                currentPlayIndex--;
                if (currentPlayIndex <= 0) {
                    $('#PlayPrev1').hide();
                    currentPlayIndex = 0;
                }
                if (currentPlayIndex >= 0) {
                    $('#PlayNext1').show();
                    $scope.playVideoInSlider($scope.listOfURL[currentPlayIndex], currentPlayIndex);
                }
            };

            $rootScope.reloadPlayListFromPlayerProfile = function (args) {
                $scope.reloadPlayListFromPlayerProfile = true;
                $scope.getVideoUrlList();
            };


            $scope.nextPlay = function () {
                currentPlayIndex++;
                if (currentPlayIndex == $scope.listOfURL.length) {
                    $('#PlayNext1').hide();
                    currentPlayIndex = $scope.listOfURL.length - 1;
                }
                if (currentPlayIndex <= $scope.listOfURL.length) {
                    $('#PlayPrev1').show();
                    $scope.playVideoInSlider($scope.listOfURL[currentPlayIndex], currentPlayIndex);
                }
            };

            //setTimeout(function () {
            //    $('#flux').bind('scroll', function () {
            //        if ($(this).scrollTop() + $(this).innerHeight() >= $(this)[0].scrollHeight) {
            //            alert('end reached');
            //            // $scope.getVideoUrlList();
            //            $scope.getVideoUrlListByUserId(_currentUserId, true);
            //        }
            //    });
            //}, 1000);


            $scope._previousClicked = function () {
                if ($scope.videoCategory.CurrentPageNo > 1) {
                    $scope.videoCategory.CurrentPageNo--;
                }
                if ($scope.playFrom === "OuterPublicProfile") {
                    $scope.getVideoUrlListByUserGuId(_currentGuid, _currentSportsId, true);
                } else if ($scope.playFrom === "PlayerSide") {
                    $scope.getVideoUrlList();
                }
                else {
                    $scope.getVideoUrlListByUserId(_currentUserId, true);
                }
            };

            $scope._nextClicked = function () {
                $scope.videoCategory.CurrentPageNo++;

                if ($scope.playFrom === "OuterPublicProfile") {
                    $scope.getVideoUrlListByUserGuId(_currentGuid, _currentSportsId, true);
                } else if ($scope.playFrom === "PlayerSide") {
                    $scope.getVideoUrlList();
                }
                else {
                    $scope.getVideoUrlListByUserId(_currentUserId, true);
                }
            };

            $scope._videoCategoryChange = function () {
                $scope.videoCategory.CurrentPageNo = 1;
                if ($scope.playFrom === "OuterPublicProfile") {
                    $scope.getVideoUrlListByUserGuId(_currentGuid, _currentSportsId, true);
                }
                else if ($scope.playFrom === "PlayerSide") {
                    $scope.getVideoUrlList();
                }
                else {
                    $scope.getVideoUrlListByUserId(_currentUserId, true);
                }
            };

        }]);


})(angular.module('ProfileVideoPlay', []));