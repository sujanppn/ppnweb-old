(function (module) {
    module.controller('OrgPlayersCtrl', ['$scope', 'API', 'dialogService', 'inform', 'blockUI', '$http', '$timeout', '$filter', 'lookup_ActiveLicenseList',
        function ($scope, API, dialogService, inform, blockUI, $http, $timeout, $filter, lookup_ActiveLicenseList) {
            window.document.title = "All Players";
            var _orgId = 0;
            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }
            var downloadBlockUI = blockUI.instances.get('downloadBlockUI');
            $scope.note = {};
            $scope._search = {};
            $scope.orgPlayerList = [];
            $scope.seasonList = [];
            $scope.defaultUserImage = baseURL + "/Content/assets/images/ppn/user.jpg";
            $scope.selectedPlayersShowInSlider = [];

            $scope._unverifiedPlayerList = [];

            $scope.IsTerminatedPlayer = false;
            $scope.IsActivePlayer = true;
            $scope.IsInactivePlayer = true;
            $scope.IsTrial30DaysPlayer = true;
            $scope.StatusModel = {
                PlayerId: '',
                UserStatusId: ''
            };
            $scope.NonSeasonPlayerOnly = false;
            $scope.IsOrgMemberOnly = false;
            $scope.commaSepratedStr = '';
            $scope.commaSepratedStr = 'activeUserstatus,inactiveUserstatus,trial30daysUserstatus';
            $scope._isShowMembershipCol = true;

            $scope._searchParams = {
                SeasonId: 0,
                SeasonName: ''
            };
            // var isEnableMembership = global.getOrgMembershipEnableFlage();
            try {
                var data = lookup_ActiveLicenseList.data;
                $scope._currentLicenseTypeDetail = {
                    licenseTypeName: data.Data.LicenseTypeName,
                    licenseTypeLookUpName: data.Data.LicenseTypeLookUpName,
                    numberOfTeamLicense: '',
                    remainingPlayersQuota: '',

                };
                var licensePackage = [];
                licensePackage = data.Data.LicensePackage;

                if (licensePackage && licensePackage.length > 0) {
                    var item = global.getMatchedPropertyByProperty(licensePackage, "PackageLookupName", "playermembership", null);
                    if (item.PackageLookupName === 'playermembership') {
                        $scope._isShowMembershipCol = false;
                    }
                }
            } catch (e) {
                console.log(e);
            }

            $timeout(function () {
                $scope.orgPlayersGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                if (data && data["Players"]) {
                                    return data["Players"] || [];
                                } else {
                                    return [];
                                }
                            },
                            total: function (data) {
                                if (data && data["Pagination"]) {
                                    return data["Pagination"].TotalRecords || 0;
                                } else {
                                    return 0;
                                }
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "PlayerName";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }
                                var filterOptions = {
                                    OrgId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    UserStatuses: $scope.commaSepratedStr,
                                    PlayerName: $scope._search.PlayerName || '',
                                    NonSeasonPlayerOnly: $scope.NonSeasonPlayerOnly,
                                    IsOrgMemberOnly: $scope.IsOrgMemberOnly,
                                    GetPlayersFromSeasonId: $scope._searchParams.SeasonId
                                };
                                API.getWithParams('/orgplayer/Get', filterOptions).then(function (data) {
                                    if (data !== undefined && data !== null) {
                                        angular.forEach(data.Data.Players, function (item, key) {
                                            if (item.UserProfileImage != null && item.UserProfileImage != '' && typeof item.UserProfileImage != 'undefined') {
                                                item.UserProfileImage = item.UserProfileImage + '?d=' + (new Date()).getMilliseconds();
                                            }
                                        });
                                        $scope.orgPlayerList = [];
                                        $scope.orgPlayerList = data.Data.Players;

                                        if ($scope._currentLicenseTypeDetail.licenseTypeLookUpName == "teamlicense") {
                                            $scope._currentLicenseTypeDetail.numberOfTeamLicense = data.Data.TeamLicenseBasicDetails.TotalPlayersLimit;
                                            $scope._currentLicenseTypeDetail.remainingPlayersQuota = data.Data.TeamLicenseBasicDetails.RemainingPlayersQuota;
                                        }

                                        e.success(data["Data"]);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                    }
                                }, function (err) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                });
                            }
                        },
                        pageSize: 100,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#orgPlayersRowTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 100,
                        pageSizes: [50, 100, 500, 1000, 2000],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_ppAll' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_ppAll'></label>",
                            width: 30
                        }, {
                            title: "",
                            field: "",
                            width: 50
                        }, {
                            title: "Player Name",
                            field: "PlayerName",
                            width: 200
                        }, {
                            title: "Gender",
                            field: "Gender",
                            width: 55
                        },
                        {
                            title: "Birth Date",
                            field: "BirthDate",
                            width: 120
                        },
                        {
                            title: "Rank",
                            field: "PlayerRank",
                            width: 45
                        },
                        {
                            title: "Graduation",
                            field: "GraduationYear",
                            width: 80
                        },
                        {
                            title: "Eval",
                            field: "Evaluation",
                            width: 35
                        },
                        {
                            title: "Status",
                            field: "UserStatus",
                            width: 55
                        }, {
                            title: "Contract",
                            field: "ContractStatus",
                            width: 100
                        }, {
                            title: "Seasons",
                            field: "AssociateSeasons",
                            width: 150,
                            sortable: false
                        },
                        {
                            field: "",
                            title: "Docs",
                            width: 50,
                            headerTemplate: '<span kendo-tooltip k-content="\'User Documents\'">Docs</span>'
                        },
                        {
                            title: "Notes",
                            width: 60,
                            sortable: false
                        },
                        {
                            title: "Membership",
                            field: "MembershipFeeCategoryShortName",
                            width: 100,
                            sortable: false,
                            hidden: $scope._isShowMembershipCol
                        },
                        {
                            title: "Last Login",
                            field: "LastLogin",
                            width: 100,
                            sortable: true,
                        }
                    ]
                };
            }, 100);

            //player video section
            $scope.VideoSliderOpen = function (UserId) {
                $scope.$broadcast('playProfileVideoByUserId', { UserId: UserId });
            };
            //player image section
            $scope.ImageSliderOpen = function (UserId) {
                $scope.$broadcast('PreviewProfileImages', { UserId: UserId });
            };


            // rank section
            $scope.playerIdForRank = 0;
            $scope.playerRank = 1;

            $scope.setRankCloseBtn = function () {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalShow('#setRank', '.page-header', 'XS');
                $('#setRank.popupSlide').removeAttr('size');

            };

            $scope.setRankCompExp = function () {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalMinMax('#setRank', '.page-header');
            };

            $scope.openPlayerRank = function (playerId, rank) {
                $scope.playerIdForRank = playerId;
                $scope.playerRank = rank;
                if (rank === null) {
                    $scope.playerRank = 1;
                }
                global.slideModalShow('#setRank', '.page-header', 'XS');
                //savePlayerRank(playerId, $scope.PlayerRank);
            };
            $scope._savePlayerRank = function () {
                savePlayerRank($scope.playerIdForRank, $scope.playerRank);
            };
            var savePlayerRank = function (playerId, playerRank) {
                var PlayerRankUpdateModel = {};
                PlayerRankUpdateModel.PlayerId = playerId;
                PlayerRankUpdateModel.PlayerRank = playerRank;
                API.post('/orgplayer/OrgPlayerRankUpdate', PlayerRankUpdateModel, { ShowLoader: true }).then(function (data) {


                    try {
                        $scope.orgPlayerSearch();
                        global.slideModalShow('#setRank', '.page-header', 'XS');
                        $('#setRank.popupSlide').removeAttr('size');
                    } catch (ex) {
                        console.log(ex);
                    }
                    //finally {
                    //    global.slideModalShow('#setRank', '.page-header', 'XS');
                    //    $('#setRank.popupSlide').removeAttr('size');
                    //    location.reload()
                    //    console.log(121212);
                    //}

                });

            };


            $scope.orgPlayerSearch = function () {
                try { $scope.orgPlayerGrid.dataSource.read(); } catch (ex) { }
            };
            var callBackFunction = function () {
                $scope.orgPlayerSearch();
            };

            $scope.orgPlayersBySeasonId = function () {
                try { $scope.orgPlayerGrid.dataSource.read(); } catch (ex) { }
            };
            var callBackFunction = function () {
                $scope.orgPlayersBySeasonId();
            };

            var arrayString = [];
            function removeItem(array, item) {
                if (array.length > 0) {
                    for (var i in array) {
                        if (array[i] == item) {
                            array.splice(i, 1);
                            break;
                        }
                    }
                }
            }
            $scope.getPlayerStatusesWise = function (item) {
                if (item === 'releasedUserstatus') {
                    if ($scope.IsTerminatedPlayer) {
                        $scope.IsActivePlayer = false;
                        $scope.IsInactivePlayer = false;
                        $scope.IsTrial30DaysPlayer = false;
                        if (arrayString.indexOf('releasedUserstatus') == -1) {
                            arrayString.push('releasedUserstatus');
                        }
                    } else {
                        removeItem(arrayString, 'releasedUserstatus');
                    }
                }
                if ($scope.IsActivePlayer) {
                    if (arrayString.indexOf('activeUserstatus') == -1) {
                        arrayString.push('activeUserstatus');
                    }
                } else {
                    removeItem(arrayString, 'activeUserstatus');
                }
                if ($scope.IsInactivePlayer) {
                    if (arrayString.indexOf('inactiveUserstatus') == -1) {
                        arrayString.push('inactiveUserstatus');
                    }
                } else {
                    removeItem(arrayString, 'inactiveUserstatus');
                }

                if ($scope.IsTrial30DaysPlayer) {
                    if (arrayString.indexOf('trial30daysUserstatus') == -1) {
                        arrayString.push('trial30daysUserstatus');
                    }
                } else {
                    removeItem(arrayString, 'trial30daysUserstatus');
                }

                $scope.commaSepratedStr = arrayString.toString();
                try { $scope.orgPlayerGrid.dataSource.read(); } catch (ex) { }
            };
            $scope.selectAllPlayers = function () {
                var len = $scope.orgPlayerList.length;
                if ($('#chk_ppAll').prop('checked')) {
                    for (var i = 0; i < len; i++) {
                        if ($scope.orgPlayerList[i].UserStatus !== 'Released') {
                            $('#chk_p' + $scope.orgPlayerList[i].PlayerId).prop('checked', true);
                        }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {
                        $('#chk_p' + $scope.orgPlayerList[i].PlayerId).prop('checked', false);
                        $('#chk_p' + $scope.orgPlayerList[i].PlayerId).removeAttr('checked');
                    }
                }
            };
            var selectedPlayers = [];
            $scope.TerminatedCount = 0;
            $scope.ActiveCount = 0;
            $scope.InactiveCount = 0;
            $scope.Trial30DaysCount = 0;
            $scope.GetContractStatusWiseOrgPlayerCount = function () {
                API.getWithParams('/OrgPlayer/GetContractStatusWiseOrgPlayerCount/' + _orgId, { ShowLoader: true }).then(function (data) {
                    if (data && data.Data && data.Data.length > 0) {
                        $scope.Trial30DaysCount = data.Data[0].Total;
                        $scope.ActiveCount = data.Data[1].Total;
                        $scope.InactiveCount = data.Data[2].Total;
                        $scope.TerminatedCount = data.Data[3].Total;
                    }
                });
            }; $scope.GetContractStatusWiseOrgPlayerCount();

            // Get current & future season list - adding player to season purpose
            $scope.moveToSeason = function () {
                API.getWithParams('/organization/getcurrentfutureorgseason/' + _orgId, { ShowLoader: true }).then(function (data) {
                    $scope.seasonList = data.Data;
                    getSelectedPlayer();
                    global.slideModalShow('#MoveToSeasonSlider', '.page-header', 'S');
                });
            };
            $scope.MoveToSeasonSliderCloseBtn = function () {
                global.slideModalShow('#MoveToSeasonSlider', '.page-header', 'S');
                $('#MoveToSeasonSlider.popupSlide').attr('size', '');
            };
            $scope.MoveToSeasonSliderCompExp = function () {
                global.slideModalMinMax('#MoveToSeasonSlider', '.page-header', 'S');
            };

            //Get Current and Future Season for Player Filter using season
            var getOrgSeasonList = function (isInit) {
                API.get('/Organization/getcurrentfutureorgseason/' + _orgId).then(function (data) {

                    if (data.Data.length > 0) {
                        $scope._lookupSeasonList = data.Data;
                    } else {
                        $scope._lookupSeasonList = [];
                    }

                });

            }; getOrgSeasonList(true);

            // Get current & future season list - removing player from season purpose
            $scope.removeFromSeason = function () {
                API.getWithParams('/organization/getcurrentfutureorgseason/' + _orgId, { ShowLoader: true }).then(function (data) {
                    $scope.seasonList = data.Data;
                    getSelectedPlayer();
                    global.slideModalShow('#RemoveFromSeasonSlider', '.page-header', 'S');
                });
            };
            $scope.RemoveFromSeasonSliderCloseBtn = function () {
                global.slideModalShow('#RemoveFromSeasonSlider', '.page-header', 'S');
                $('#RemoveFromSeasonSlider.popupSlide').attr('size', '');
            };
            $scope.RemoveFromSeasonSliderCompExp = function () {
                global.slideModalMinMax('#RemoveFromSeasonSlider', '.page-header', 'S');
            };
            var selectedPlayersShowInSlider = [];
            var getSelectedPlayer = function () {
                var len = $scope.orgPlayerList.length;
                selectedPlayersShowInSlider = [];
                for (var i = 0; i < len; i++) {
                    if ($('#chk_p' + $scope.orgPlayerList[i].PlayerId).prop('checked')) {
                        selectedPlayersShowInSlider.push($scope.orgPlayerList[i]);
                    }
                }
                $scope.selectedPlayersShowInSlider = selectedPlayersShowInSlider;
            };
            $scope.removeFromSelectedList = function (item) {
                var index = $scope.selectedPlayersShowInSlider.indexOf(item)
                $scope.selectedPlayersShowInSlider.splice(index, 1);
                for (var i = 0; i < $scope.orgPlayerList.length; i++) {
                    if ($scope.orgPlayerList[i].PlayerId == item.PlayerId) {
                        $('#chk_p' + $scope.orgPlayerList[i].PlayerId).removeAttr('checked');
                    }
                }
            };
            $scope._moveOrgPlayerToSeasion = function (item) {
                var len = $scope.orgPlayerList.length;
                selectedPlayers = [];
                for (var i = 0; i < len; i++) {
                    if ($('#chk_p' + $scope.orgPlayerList[i].PlayerId).prop('checked')) {
                        selectedPlayers.push($scope.orgPlayerList[i].PlayerId);
                    }
                }
                if (selectedPlayers.length === 0) {
                    alert("No players are selected ! Please check mark players to continue.");
                    return;
                }
                else {
                    if (confirm('Do you want to move the selected players in "' + item.SeasonName + '"  ?')) {
                        var orgPlayerToSeasonViewModel = {
                            OrgId: _orgId,
                            SeasonId: item.SeasonId,
                            PlayerIds: selectedPlayers
                        };
                        API.post('/orgplayer/CopyPlayersToSeason', orgPlayerToSeasonViewModel).then(function (data) {
                            //uncheck all checkboxes
                            $('#chk_ppAll').prop('checked', false);
                            $('#chk_ppAll').removeAttr('checked');
                            $scope.selectAllPlayers();
                            try { $scope.orgPlayerGrid.dataSource.read(); } catch (e) { }
                            $scope.selectedPlayersShowInSlider = [];
                            selectedPlayersShowInSlider = [];
                            global.slideModalShow('#MoveToSeasonSlider', '.page-header', 'S');
                            $('#MoveToSeasonSlider.popupSlide').attr('size', '');
                        });
                    }
                }
            };

            //Remove player from season
            $scope._removeOrgPlayerFromSeason = function (item) {
                var len = $scope.orgPlayerList.length;
                selectedPlayers = [];
                for (var i = 0; i < len; i++) {
                    if ($('#chk_p' + $scope.orgPlayerList[i].PlayerId).prop('checked')) {
                        selectedPlayers.push($scope.orgPlayerList[i].PlayerId);
                    }
                }
                if (selectedPlayers.length === 0) {
                    alert("No players are selected ! Please check mark players to continue.");
                    return;
                }
                else {
                    if (confirm('Do you want to remove the selected players from "' + item.SeasonName + '"  ?')) {
                        var orgPlayerToSeasonViewModel = {
                            OrgId: _orgId,
                            SeasonId: item.SeasonId,
                            PlayerIds: selectedPlayers
                        };
                        API.post('/orgplayer/RemovePlayersFromSeason', orgPlayerToSeasonViewModel).then(function (data) {
                            //uncheck all checkboxes
                            $('#chk_ppAll').prop('checked', false);
                            $('#chk_ppAll').removeAttr('checked');
                            $scope.selectAllPlayers();
                            try { $scope.orgPlayerGrid.dataSource.read(); } catch (e) { }
                            $scope.selectedPlayersShowInSlider = [];
                            selectedPlayersShowInSlider = [];
                            global.slideModalShow('#RemoveFromSeasonSlider', '.page-header', 'S');
                            $('#RemoveFromSeasonSlider.popupSlide').attr('size', '');
                        });
                    }
                }
            };
            //Copy to child org
            $scope.childOrgModel = {
                SelectedChildOrgId: 0,
                ChildOrgList: []
            };

            $scope.childOrgModel.ChildOrgList = [];
            $scope.childOrgModel.SelectedChildOrgId = 0;

            //$scope.openCopyToChildOrgSlider = function () {
            //    API.get("/Organization/All/" + _orgId).then(function (data) {
            //        if (data.Data && data.Data.length) {
            //            var idx = global.getMatchedIndexByObject(data.Data, 'OrganizationId', _orgId);
            //            if (idx > -1) {
            //                data.Data.splice(idx, 1);
            //            }
            //            $scope.childOrgModel.ChildOrgList = [];
            //            $scope.childOrgModel.ChildOrgList = angular.copy(data.Data);

            //            if ($scope.childOrgModel.ChildOrgList && $scope.childOrgModel.ChildOrgList.length) {
            //                if (!$scope.childOrgModel.SelectedChildOrgId) {
            //                    $scope.childOrgModel.SelectedChildOrgId = $scope.childOrgModel.ChildOrgList[0].OrganizationId;
            //                }
            //            } else {
            //                // alert('Child organization not found !');
            //                return;
            //            }
            //        }
            //        getSelectedPlayer();
            //        global.slideModalShow('#copyToChildOrgSlider', '.page-header', 'S');
            //    });
            //};


			$scope.openCopyToChildOrgSlider = function () {
				var isSportsWise = false;
				API.get("/Organization/GetAllOrgsWithAdminPermission/" + _orgId + "/" + isSportsWise).then(function (data) {
                    if (data.Data && data.Data.length) {
						$scope.childOrgModel.ChildOrgList = data.Data;
                        if ($scope.childOrgModel.ChildOrgList && $scope.childOrgModel.ChildOrgList.length) {
                            if (!$scope.childOrgModel.SelectedChildOrgId) {
                                $scope.childOrgModel.SelectedChildOrgId = $scope.childOrgModel.ChildOrgList[0].OrganizationId;
                            }
                        } else {
                            // alert('Child organization not found !');
                            return;
                        }
                    }
                    getSelectedPlayer();
                    global.slideModalShow('#copyToChildOrgSlider', '.page-header', 'S');
                });
            };


            $scope.onChildOrgChange = function (orgId) {
                $scope.childOrgModel.SelectedChildOrgId = orgId;
            };
            $scope.copyPlayersToChildOrg = function () {
                if (confirm("Do you want to copy these players ?")) {
                    var len = $scope.orgPlayerList.length;
                    var selectedUserIds = [];
                    for (var i = 0; i < len; i++) {
                        if ($('#chk_p' + $scope.orgPlayerList[i].PlayerId).prop('checked')) {
                            selectedUserIds.push($scope.orgPlayerList[i].UserId);
                        }
                    }
                    var obj = {
                        FromOrgId: _orgId,
                        ToOrgId: $scope.childOrgModel.SelectedChildOrgId,
                        UserIds: selectedUserIds
                    };

                    API.post("/OrgPlayer/CopyPlayersToOrganization", obj).then(function (data) {
                        $('#chk_ppAll').prop('checked', false);
                        $('#chk_ppAll').removeAttr('checked');
                        $scope.selectAllPlayers();
                        try { $scope.orgPlayerGrid.dataSource.read(); } catch (e) { }
                        $scope.selectedPlayersShowInSlider = [];
                        selectedPlayersShowInSlider = [];
                        global.slideModalShow('#copyToChildOrgSlider', '.page-header', 'S');
                        $('#copyToChildOrgSlider.popupSlide').attr('size', '');
                    });
                }
            };
            $scope.copyToChildOrgSliderCloseBtn = function () {
                global.slideModalShow('#copyToChildOrgSlider', '.page-header', 'S');
                $('#copyToChildOrgSlider.popupSlide').attr('size', '');
            };
            $scope.copyToChildOrgSliderCompExp = function () {
                global.slideModalMinMax('#copyToChildOrgSlider', '.page-header', 'S');
            };
            $scope.userStatusModel = {
                PlayerId: 0,
                UserStatusId: 0
            };
            $scope.userStatusLookup = [];
            var getUserStatusLookup = function () {
                API.get('/CommonLookup/GetGeneralLookupJSON/USERSTATUS').then(function (data) {
                    if (data['USERSTATUS']) {
                        $scope.userStatusLookup = data['USERSTATUS'];
                    }
                });
            };
            getUserStatusLookup();
            var previousStatus = "";
            $scope._changeUserStatus = function (player) {
                previousStatus = global.getMatchedPropertyByProperty($scope.userStatusLookup, "Id", player.UserStatusId, "LookUp");
                $scope.userStatusModel.PlayerId = player.PlayerId;
                $scope.userStatusModel.UserStatusId = player.UserStatusId;
                $scope.userStatusModel.PlayerName = player.PlayerName;
                global.slideModalShow('#userStatusSlider', '.page-header', 'S');
            };
            $scope._updateUserStatus = function () {
                var playerId = $scope.userStatusModel.PlayerId;
                if (playerId && playerId !== '0') {
                    var obj = {
                        PlayerId: playerId,
                        UserStatusId: $scope.userStatusModel.UserStatusId
                    };
                    $scope.StatusModel = obj;
                    var currentStatus = global.getMatchedPropertyByProperty($scope.userStatusLookup, "Id", $scope.userStatusModel.UserStatusId, "LookUp");
                    if (previousStatus == 'releasedUserstatus' && currentStatus == 'activeUserstatus' && currentStatus != '' && currentStatus != null) {
                        $('#dialog_confirm_map').modal();
                        $('.modal-backdrop').appendTo('#userStatusSlider');
                    } else if (previousStatus == 'inactiveUserstatus' && currentStatus == 'activeUserstatus' && currentStatus != '' && currentStatus != null) {
                        $('#dialog_confirm_map').modal();
                        $('.modal-backdrop').appendTo('#userStatusSlider');
                    }
                    else {
                        API.post('/orgplayer/StatusUpdate', JSON.stringify(obj)).then(function (data) {
                            try { $scope.orgPlayerGrid.dataSource.read(); } catch (e) { }
                            $scope.GetContractStatusWiseOrgPlayerCount();
                            global.slideModalShow('#userStatusSlider', '.page-header', 'S');
                        });
                    }
                }
            };
            $scope.confirmOk = function () {
                API.post('/orgplayer/StatusUpdate', JSON.stringify($scope.StatusModel)).then(function (data) {
                    try { $scope.orgPlayerGrid.dataSource.read(); } catch (e) { }
                    $('#dialog_confirm_map').modal('hide');
                    $scope.GetContractStatusWiseOrgPlayerCount();
                    global.slideModalShow('#userStatusSlider', '.page-header', 'S');
                });
            };
            $scope.userStatusSliderCloseBtn = function () {
                global.slideModalShow('#userStatusSlider', '.page-header', 'S');
                $('#MoveToSeasonSlider.popupSlide').attr('size', '');
            };
            $scope.userStatusSliderCloseBtn = function () {
                global.slideModalShow('#userStatusSlider', '.page-header', 'S');
                $('#RemoveFromSeasonSlider.popupSlide').attr('size', '');
            };
            $scope.userStatusSliderCompExp = function () {
                global.slideModalMinMax('#userStatusSlider', '.page-header', 'S');

            };

            $scope.callFromChildFun = function () {
                try { $scope.orgPlayerGrid.dataSource.read(); } catch (e) { }
            }
            //User status - end
            $scope.splitStringToHtmlWithLineBreak = function (str) {
                try {
                    var html = "<ul class='listStyleBoldUl'>";
                    if (str) {
                        var arr = str.split(",");
                        for (var i = 0; i < arr.length; i++) {
                            html += "<li>" + arr[i] + "</li>";
                        }
                        html += "</ul>";
                        return html;
                    }
                    else {
                        return str;
                    }
                } catch (e) {
                    console.log(e);
                    return "";
                }
            };
            var _playerId = 0;
            var getNoteList = function (playerId) {
                _playerId = playerId;
                //$scope.note.Notes = notes;
                var model = {};
                model.playerId = playerId;
                API.getWithParams('/orgplayer/OrgPlayerNotesGet', model, { showLoader: true }).then(function (data) {
                    $scope._noteList = data['Data'];
                });
            };

            $scope._selectedPlayerFirstName = "";
            $scope._selectedPlayerLastName = "";

            $scope.getNote = function (data) {
                
                getNoteList(data.PlayerId);
                global.slideModalShow('#noteInOrgPlayersSlider', '.page-header', 'S');
                $scope._selectedPlayerFirstName = data.FirstName;
                $scope._selectedPlayerLastName = data.LastName;

            };

            $scope.noteInOrgPlayersSliderCloseBtn = function () {
                global.slideModalShow('#noteInOrgPlayersSlider', '.page-header', 'S');
                $('#noteInOrgPlayersSlider.popupSlide').attr('size', '');
            };
            $scope.noteInOrgPlayersSliderCompExp = function () {
                global.slideModalMinMax('#noteInOrgPlayersSlider', '.page-header', 'S');
            };
            $scope.saveNotesInOrgPlayer = function () {
                var obj = {
                    PlayerId: _playerId,
                    Note: $scope.note.Notes,
                };
                API.post('/orgplayer/OrgPlayerNotesUpdateV2', JSON.stringify(obj)).then(function (data) {
                     try { $scope.orgPlayerGrid.dataSource.read(); } catch (ex) { }
                     $scope.noteInOrgPlayersSliderCloseBtn();
                    $scope.note.Notes = '';
                    getNoteList(_playerId);
                });
            };

            //Print Notes
            function nWin() {

                var divToPrint = document.getElementById('noteListWindow');
                var htmlToPrint = '' +
                    '<style type="text/css">' +
                    'table th, th {' +
                    'text-align: left' +
                    '}' +
                    'table{' +
                    ' border-collapse: collapse;' +
                    'width: 100%;' +
                    '}' +
                    'th, td{' +
                    'padding: 10px;' +
                    'border: 1px solid #ddd;' +
                    '}' +
                    '</style>';
                htmlToPrint += divToPrint.outerHTML;
                newWin = window.open("");
                newWin.document.write(htmlToPrint);
                newWin.print();
                newWin.close();
            };

            $scope.printReport = function () {
                nWin();
            };


            //Player contract common module
            $scope._viewPlayerContract = function (userId, name, birthDate, userImage) {
                if (userId) {
                    $scope.$broadcast('openPlayerContract', { UserId: userId, FullName: name, BirthDate: birthDate, UserImage: userImage, UserType: 'P' });
                }
            };
            $scope.$on('reloadGridAfterContractUpdate', function (event) {
                try { $scope.orgPlayerGrid.dataSource.read(); } catch (ex) { console.log(ex); }
            });
            $scope._addPlayerSlider = function () {
                $scope.$broadcast('addPlayerActive', {});
                global.slideModalShow('#AddPlayerFromAllPlayerSlider', '.page-header', 'S');
			};

			$scope._addMultiPlayerSlider = function () {
				$scope.$broadcast('addMultiPlayer', {});
				global.slideModalShow('#AddMultiPlayerSlider', '.page-header', 'S');
			};

			//view unverified player sider

            $scope._unregisteredPlayerListSlider = function (isOpenSlider) {
                API.get('/orgplayer/UnverifiedPlayerListGet/' + _orgId).then(function (data) {
                    if (data && data.Data) {
                        $scope._unverifiedPlayerList = data.Data;
                    }
                });
                if (isOpenSlider) {
                    global.slideModalShow('#UnverifiedPlayerListSlider', '.page-header', 'S');
                }
            };

            $scope._unregisteredPlayerDelete = function (id) {

                dialogService.showDialog('Delete Confirmation', 'Are you sure you want to remove?')
                    .then(function () {

                        API.delete('/orgplayer/UnverifiedPlayerDelete/' + id).then(function (data) {
                            $scope._unregisteredPlayerListSlider(false);
                        });

                    });
            };
			

            // User Doc - same as player tracker
            $scope._userDocList = [];
            $scope._previewImgURL = '';
            var getUserDocuments = function (playerId) {
                API.get('/Organization/GetOrgPlayerDocs/' + playerId + '/' + _orgId).then(function (data) {
                    $scope._userDocList = data;
                });
            };
            $scope._viewUserDocList = function (playerId) {
                getUserDocuments(playerId);
                global.slideModalShow('#UserDocumentInPlayerTracker', '.page-header', 'S');
            };
            $scope.UserDocumentInPlayerTrackerCloseBtn = function () {
                global.slideModalShow('#UserDocumentInPlayerTracker', '.page-header', 'S');
                $('#UserDocumentInPlayerTracker.popupSlide').attr('size', '');
            };
            $scope.UserDocumentInPlayerTrackerCompExp = function () {
                global.slideModalMinMax('#UserDocumentInPlayerTracker', '.page-header', 'S');
            };
            $scope._downloadUserDoc = function (docId, filename) {
                downloadBlockUI.start('downloading....');
                $http({
                    method: 'GET',
                    cache: false,
                    url: apiURL + '/Organization/DownloadPlayerDoc/' + docId,
                    responseType: 'arraybuffer',
                    headers: {
                        'Content-Type': 'application/json; charset=utf-8'
                    }
                }).success(function (data, status) {
                    var contentType = 'application/octet-stream';
                    var success = false;
                    try {
                        if (typeof Blob !== "function") {
                            console.log("Bob !function");
                        }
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
                        console.log("Method failed with the following exception:");
                        downloadBlockUI.stop();
                        console.log(ex);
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
                                    var blob = new Blob([data], { type: octetStreamMime });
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
                    downloadBlockUI.stop();
                }).error(function (data, status) {
                    console.log("Request failed with status: " + status);
                    downloadBlockUI.stop();
                    inform.add('Could not download this file.', { "type": "danger", "ttl": 3000 });
                });
            };
            $scope._previewImageDoc = function (imgURL) {
                $scope._previewImgURL = imgURL;
                global.slideModalShow('#DocumentPreviewImgInPlayerTracker', '.page-header', 'S');
            };
            $scope.DocumentPreviewImgInPlayerTrackerCloseBtn = function () {
                global.slideModalShow('#DocumentPreviewImgInPlayerTracker', '.page-header', 'S');
                $('#DocumentPreviewImgInPlayerTracker.popupSlide').attr('size', '');
            };
            $scope.DocumentPreviewImgInPlayerTrackerCompExp = function () {
                global.slideModalMinMax('#DocumentPreviewImgInPlayerTracker', '.page-header', 'S');
            };

            //Org Membership
            $scope.addEditMembership = function (params) {
                if (params) {
                    var member = {
                        OrgMemberShipFeeCategoryId: params.OrgMembershipFeeCategoryId,
                        MembershipTypeId: params.MembershipTypeId,
                        MembershipFee: params.MembershipFee,
                        DiscountAmt: params.DiscountAmt,
                        TotalAmt: params.MembershipFeeAmount,
                        EffectiveFromDate: moment(params.EffectiveDate).format("MM/DD/YYYY"),
                        EffectiveToDate: moment(params.EffectiveToDate).format("MM/DD/YYYY"),
                        OrgId: _orgId,
                        UserFullName: params.PlayerName,
                        OrgMembershipRegistrationId: params.OrgMembershipRegistrationId,
                        UserId: params.UserId,
                        CallFrom:'allplayer'
                    };
                    $scope.$broadcast("OrgMembershipRegistrationForm", member, callBackFunction);
                }
                else {
                    // $scope.$broadcast("OrgMembershipRegistrationForm");
                }
            };

            //Print And Export.............

            $scope._organizationName = '';
            $scope._cityName = '';

            var roleList = JSON.parse(localStorage._Roles).ROLELIST;
            var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null));

            if (currentOrg) {
                $scope._organizationName = currentOrg.OrganizationName;
                $scope._cityName = currentOrg.City;
            }

            $scope._orgLogo = '';
            if (localStorage._UserType == 'Coach') {
                $scope._orgLogo = apiBaseURL + localStorage._OrgLogo;
            }

            $scope._listOfPlayersData = [];
            $scope.commaSepratedStrPrint = '';
            var arrayStringPrint = [];

            $scope._isActive = false;
            $scope._isInactive = false;
            $scope._isTerminated = false;
            $scope._is30DaysTrial = false;


            $scope.listOfFields = [
                {
                    Name: '_isImage',
                    DName: 'Image',
                    Value: false,
                    DpOrder: 1
                },
                {
                    Name: '_isFName',
                    DName: 'First Name',
                    Value: false,
                    DpOrder: 2
                },
                {
                    Name: '_isLName',
                    DName: 'Last Name',
                    Value: false,
                    DpOrder: 3
                },
                {
                    Name: '_isEmail',
                    DName: 'Email',
                    Value: false,
                    DpOrder: 4
                },
                {
                    Name: '_isFormattedPhoneNumber',
                    DName: 'Phone',
                    Value: false,
                    DpOrder: 5
                },
                {
                    Name: '_isGender',
                    DName: 'Gender',
                    Value: false,
                    DpOrder: 6
                },
                {
                    Name: '_isDob',
                    DName: 'DOB',
                    Value: false,
                    DpOrder: 7
                },
                {
                    Name: '_isGraduation',
                    DName: 'Graduation',
                    Value: false,
                    DpOrder: 8
                },
                {
                    Name: '_isStatus',
                    DName: 'Status',
                    Value: false,
                    DpOrder: 9
                },
                {
                    Name: '_isParentName',
                    DName: 'Parent Name',
                    Value: false,
                    DpOrder: 10
                },
                {
                    Name: '_isParentEmail',
                    DName: 'Parent Email',
                    Value: false,
                    DpOrder: 11
                },
                {
                    Name: '_isParentAddress',
                    DName: 'Parent Address',
                    Value: false,
                    DpOrder: 12
                },
                {
                    Name: '_isHeight',
                    DName: 'Height',
                    Value: false,
                    DpOrder: 13
                },
                {
                    Name: '_isWeight',
                    DName: 'Weight',
                    Value: false,
                    DpOrder: 14
                },
                {
                    Name: '_isJerseyNumber',
                    DName: 'Jersey Number',
                    Value: false,
                    DpOrder: 15
                },
                {
                    Name: '_isPlayerCity',
                    DName: 'Player City',
                    Value: false,
                    DpOrder: 16
                },
                {
                    Name: '_isPlayerStateName',
                    DName: 'Player State Name',
                    Value: false,
                    DpOrder: 17
                },
                {
                    Name: '_isPlayerZipCode',
                    DName: 'Player ZipCode',
                    Value: false,
                    DpOrder: 18
                },
                {
                    Name: '_isPlayerAddress1',
                    DName: 'PlayerAddress1',
                    Value: false,
                    DpOrder: 19
                },
                {
                    Name: '_isPlayerAddress2',
                    DName: 'PlayerAddress2',
                    Value: false,
                    DpOrder: 20
                },
                {
                    Name: '_isParentCity',
                    DName: 'Parent City',
                    Value: false,
                    DpOrder: 21
                },
                {
                    Name: '_isParentStateName',
                    DName: 'Parent State Name',
                    Value: false,
                    DpOrder: 22
                },
                {
                    Name: '_isParentZipCode',
                    DName: 'Parent Zip Code',
                    Value: false,
                    DpOrder: 23
                },
                {
                    Name: '_isOrganizationName ',
                    DName: 'Organization Name ',
                    Value: false,
                    DpOrder: 24
                },
                {
                    Name: '_isParentPhoneNumber ',
                    DName: 'Parent PhoneNumber',
                    Value: false,
                    DpOrder: 25
                },
                {
                    Name: '_isParentCellNumber',
                    DName: 'Parent CellNumber',
                    Value: false,
                    DpOrder: 26
                },
                {
                    Name: '_isAssociateSeasons',
                    DName: 'Seasons',
                    Value: false,
                    DpOrder: 27
                }
                
            ];

            var col = [];
            var setCols = function () {
                col = [
                    {
                        Name: "#",
                        DName: "#",
                        DpOrder: 0
                    }
                ];
            }; setCols();

            $scope.getAllPlayers = function (value) {
                var dir = "asc";
                var field = "PlayerName";
                var filterOptions = {
                    OrgId: _orgId,
                    PageNumber: 1,
                    PageSize: 10000,
                    Dir: dir,
                    Field: field,
                    UserStatuses: $scope.commaSepratedStrPrint,
                    PlayerName: $scope._search.PlayerName || '',
                    GetPlayersFromSeasonId: $scope._searchParams.SeasonId,
                    //NonSeasonPlayerOnly: $scope.NonSeasonPlayerOnly,
                    //: $scope.IsOrgMemberOnly
                };

                API.getWithParams('/orgplayer/Get', filterOptions, { ShowLoader: true }).then(function (data) {
                    if (data !== undefined && data !== null) {
                        angular.forEach(data.Data.Players, function (item, key) {
                            if (item.UserProfileImage != null && item.UserProfileImage != '' && typeof item.UserProfileImage != 'undefined') {
                                item.UserProfileImage = item.UserProfileImage + '?d=' + (new Date()).getMilliseconds();
                            }
                        });
                        $scope._listOfPlayersData = [];
                        angular.copy(data.Data.Players, $scope._listOfPlayersData);
                        var data = global.getMatchedPropertyByProperty($scope.listOfFields, 'Value', true, null);
                        if (data) {
                            createTableHeader();
                            if (value == 'export') {
                                fnExcelReport();
                            } else {
                                PrintDiv();
                            }
                        } else {
                            alert('Please select fields.');
                        }
                    }
                }, function (err) {
                    console.log(err);
                });
            };
            $scope._callPlayerList = function (val) {
                setCols();
                for (var i = 0; i < $scope.listOfFields.length; i++) {
                    $scope.listOfFields[i].Value = true;
                    var m = {};
                    m.Name = $scope.listOfFields[i].Name;
                    m.DName = $scope.listOfFields[i].DName;
                    m.DpOrder = $scope.listOfFields[i].DpOrder;
                    col.push(m);
                }

                if (val == 'print') {
                    $scope._isPrintAndExportHideShow = true;
                } else {
                    $scope._isPrintAndExportHideShow = false;
                }
                $scope._isActive = true;
                $scope._isInactive = true;
                $scope._is30DaysTrial = true;
                $scope._isTerminated = false;
                $scope.commaSepratedStrPrint = "";
                $scope.commaSepratedStrPrint = 'activeUserstatus,inactiveUserstatus,trial30daysUserstatus';
            };

            $scope.getPlayerStatusesWisePrint = function (item) {
                if (item == 'releasedUserstatus') {
                    if ($scope._isTerminated) {
                        if (arrayStringPrint.indexOf('releasedUserstatus') == -1) {
                            arrayStringPrint.push('releasedUserstatus');
                        }
                    } else {
                        removeItem(arrayStringPrint, 'releasedUserstatus');
                    }
                }
                if ($scope._isActive) {
                    if (arrayStringPrint.indexOf('activeUserstatus') == -1) {
                        arrayStringPrint.push('activeUserstatus');
                    }
                } else {
                    removeItem(arrayStringPrint, 'activeUserstatus');
                }
                if ($scope._isInactive) {
                    if (arrayStringPrint.indexOf('inactiveUserstatus') == -1) {
                        arrayStringPrint.push('inactiveUserstatus');
                    }
                } else {
                    removeItem(arrayStringPrint, 'inactiveUserstatus');
                }
                if ($scope._is30DaysTrial) {
                    if (arrayStringPrint.indexOf('trial30daysUserstatus') == -1) {
                        arrayStringPrint.push('trial30daysUserstatus');
                    }
                } else {
                    removeItem(arrayStringPrint, 'trial30daysUserstatus');
                }
                $scope.commaSepratedStrPrint = "";
                $scope.commaSepratedStrPrint = arrayStringPrint.toString();
            };


            $scope.createTable = function (item) {
                if (item.Value) {
                    var m = {};
                    m.Name = item.Name;
                    m.DName = item.DName;
                    m.DpOrder = item.DpOrder;
                    col.push(m);
                } else {
                    for (var i = 0; i < col.length; i++) {
                        if (col[i].Name == item.Name) {
                            col.splice(i, 1);
                        }
                    }
                }
                col.sort(function (a, b) {
                    return parseFloat(a.DpOrder) - parseFloat(b.DpOrder);
                });

                if (col.length > 1) {
                    createTableHeader();
                }
            };

            var createTableHeader = function () {

                var divContainer = document.getElementById("showData");
                divContainer.innerHTML = "";

                // CREATE DYNAMIC TABLE.
                var table = document.createElement("table");
                table.setAttribute("id", "printExportTable");

                //Create HTML Table heaer row Using the col array heaer
                var tr = table.insertRow(-1);                   // TABLE ROW.
                for (var i = 0; i < col.length; i++) {
                    var th = document.createElement("th");      // TABLE HEADER.
                    th.innerHTML = col[i].DName;
                    tr.appendChild(th);
                }

                // ADD JSON DATA TO THE TABLE AS ROWS.
                var renderData = function (item, status, i) {
                    if (item.UserStatus == status) {
                        tr = table.insertRow(-1);
                        for (var j = 0; j < col.length; j++) {
                            var tabCell = tr.insertCell(-1);

                            if (col[j].Name == '#') {
                                tabCell.innerHTML = "<span>" + i + "</span>";
                            }

                            if (col[j].Name == '_isImage') {
                                item.UserProfileImage = item.UserProfileImage ? item.UserProfileImage : $scope.defaultUserImage;
                                tabCell.innerHTML = "<span>" + '<img src="' + item.UserProfileImage + '" width="45" height="45">' + "</span>";
                            }
                            if (col[j].Name == '_isFName') {
                                tabCell.innerHTML = item.FirstName;
                            }
                            if (col[j].Name == '_isLName') {
                                tabCell.innerHTML = item.LastName;
                            }
                            if (col[j].Name == '_isStatus') {
                                tabCell.innerHTML = item.UserStatus;
                            }

                            if (col[j].Name == '_isGraduation') {
                                tabCell.innerHTML = item.GraduationYear;
                            }
                            if (col[j].Name == '_isGender') {
                                tabCell.innerHTML = item.Gender;
                            }
                            if (col[j].Name == '_isDob') {
                                tabCell.innerHTML = $filter('date')(item.BirthDate, "MM/dd/yyyy", "UTC");
                            }
                            if (col[j].Name == '_isEmail') {
                                tabCell.innerHTML = item.Email;
                            }
                            if (col[j].Name == '_isParentName') {
                                tabCell.innerHTML = item.ParentName;
                            }
                            if (col[j].Name == '_isParentEmail') {
                                tabCell.innerHTML = item.ParentEmail;
                            }
                            if (col[j].Name == '_isParentAddress') {
                                tabCell.innerHTML = item.ParentAddress;
                            }
                            if (col[j].Name == '_isHeight') {
                                tabCell.innerHTML = item.Height;
                            }
                            if (col[j].Name == '_isWeight') {
                                tabCell.innerHTML = item.Weight;
                            }
                            if (col[j].Name == '_isJerseyNumber') {
                                tabCell.innerHTML = item.JerseyNumber;
                            }
                            if (col[j].Name == '_isPlayerCity') {
                                tabCell.innerHTML = item.PlayerCity;
                            }
                            if (col[j].Name == '_isPlayerStateName') {
                                tabCell.innerHTML = item.PlayerStateName;
                            }
                            if (col[j].Name == '_isPlayerZipCode') {
                                tabCell.innerHTML = item.PlayerZipCode;
                            }
                            if (col[j].Name == '_isOrganizationName') {
                                tabCell.innerHTML = item.OrganizationName;
                            }
                            if (col[j].Name == '_isPlayerAddress1') {
                                tabCell.innerHTML = item.PlayerAddress1;
                            }
                            if (col[j].Name == '_isPlayerAddress2') {
                                tabCell.innerHTML = item.PlayerAddress2;
                            }
                            if (col[j].Name == '_isFormattedPhoneNumber') {
                                tabCell.innerHTML = item.FormattedPhoneNumber;
                            }
                            if (col[j].Name == '_isParentCity') {
                                tabCell.innerHTML = item.ParentCity;
                            }
                            if (col[j].Name == '_isParentStateName') {
                                tabCell.innerHTML = item.ParentStateName;
                            }
                            if (col[j].Name == '_isParentZipCode') {
                                tabCell.innerHTML = item.ParentZipCode;
                            }
                            if (col[j].Name == '_isOrganizationName ') {
                                tabCell.innerHTML = item.OrganizationName;
                            }
                            if (col[j].Name == '_isParentPhoneNumber') {
                                tabCell.innerHTML = item.ParentPhoneNumber;
                            }
                            if (col[j].Name == '_isParentCellNumber') {
                                tabCell.innerHTML = item.ParentCellNumber;
                            }
                            if (col[j].Name == '_isAssociateSeasons') {
                                tabCell.innerHTML = item.AssociateSeasons;
                            }
                            

                        }
                    }
                };

                for (var i = 0; i < $scope._listOfPlayersData.length; i++) {

                    if ($scope._isActive) {
                        if ($scope._listOfPlayersData[i].UserStatus == "Active") {
                            renderData($scope._listOfPlayersData[i], "Active", (i + 1));
                        }
                    }
                    if ($scope._isInactive) {
                        if ($scope._listOfPlayersData[i].UserStatus == "Inactive") {
                            renderData($scope._listOfPlayersData[i], "Inactive", (i + 1));
                        }
                    }

                    if ($scope._isTerminated) {
                        if ($scope._listOfPlayersData[i].UserStatus == "Terminated") {
                            renderData($scope._listOfPlayersData[i], "Terminated", (i + 1));
                        }
                    }

                    if (!$scope._isTerminated && !$scope._isActive && !$scope._isInactive) {
                        renderData($scope._listOfPlayersData[i], $scope.orgPlayerList[i].UserStatus, (i + 1));
                    }
                }

                // FINALLY ADD THE NEWLY CREATED TABLE WITH JSON DATA TO A CONTAINER.
                divContainer.appendChild(table);
            };

            function PrintDiv() {
                var divToPrint = document.getElementById('printSectionPlayers');
                var popupWin = window.open('', '_blank');
                popupWin.document.open();
                popupWin.document.write('<html> <head><style>table{font-family: Roboto, "Helvetica Neue", Helvetica, Arial, sans-serif;}table, th, td {border: 1px solid #e3e3e3;border-collapse: collapse;color: #4a4a4a;}th, td {padding: 5px;}th {text-align: left;} .activity-log-footer {position: absolute;bottom: 0; width: 100%;visibility:hidden;}table tr:nth-child(even){background:#f7f7f7;}</style></head><body onload="window.print()"> ' + divToPrint.innerHTML + '   </html>');
                popupWin.document.close();
            }

            function fnExcelReport() {

                var tab_text = '<table class="table table-striped" border="1px" style="font-size:15px" ">';
                var textRange;
                var j = 0;
                var tab = document.getElementById('printExportTable'); // id of table
                var copyTab = tab;
                var lines = copyTab.rows.length;
                // the first headline of the table
                if (lines > 0) {
                    tab_text = tab_text + '<tr bgcolor="#DFDFDF">' + tab.rows[0].innerHTML + '</tr>';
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
                    sa = window.open('data:application/vnd.ms-excel,' + encodeURIComponent(tab_text));
                return (sa);
            }

            //var exportNew = function () {
            //    window.open('data:application/vnd.ms-excel,' + encodeURIComponent($('div[id$=showData]').html()));
            //    e.preventDefault();
            //};

            $scope.printAndExportTable = function (value) {
                $scope.getAllPlayers(value);
            };

			$scope.UnverifiedPlayerListSliderCompExp = function () {
				global.slideModalMinMax('#UnverifiedPlayerListSlider', '.page-header', 'S');
			};

			$scope.UnverifiedPlayerListSliderCloseBtn = function () {
				global.slideModalShow('#UnverifiedPlayerListSlider', '.page-header', 'S');
				$('#UnverifiedPlayerListSlider.popupSlide').attr('size', '');
			};


            global.sliderResize();
        }]);
})(angular.module('AdminCoachModuleSPA'));