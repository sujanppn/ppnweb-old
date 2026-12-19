
(function (module) {

    module.controller("PlayerTrackerCtrl", ["$scope", "API", "$http", "inform", '$rootScope', 'blockUI', function ($scope, API, $http, inform, $rootScope, blockUI) {

        $scope.baseUrlb = baseURL;
        $scope.amt = null;

        window.document.title = "Player Tracker";
        var _orgId = 0;
        var _seasonId = 0;
        var dummyImage = baseURL + '/Content/images/dummy-profile-img.png';
        $scope._pTrackerList = [];
        $scope._seasonTeamList = [];
        $scope._search = {
            SeasonTeamId: '',
            PlayerName: ''
        };
        $scope.showAllSeasonTeams = true;
        $scope._newPlayer = {};
        $scope._trackerLookup = {
            PLAYERPOSITION: [],
            HITTERTYPE: [],
            ELIGIBLETEAM: []
        };
        //$scope.userStatusLookup = [];
        $scope.ageLevelLookup = [];
        $scope.selectOptions = {
            PreferredPositionList: {},
            EligibleTeamList: {},
            HitterTypeList: {}
        };

        $scope.isEligibility = false;

        $scope.playerNotes = {};

        var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

        var mapper = {
            Id: 'Id',
            Value: 'Value'
        };

        var _headerEligibility = [];
        $scope._eligibilityColumns = [];
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }
        else {
            location.assign(baseURL + '/ErrorPage/default');
        }
        if (localStorage._OrgSeasonId) {
            _seasonId = localStorage._OrgSeasonId;
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = parseInt(localStorage._OrgSportsId);
            $scope._sportsName = localStorage._OrgSportsName;
        }

        var getPlayerTrackerLookUp = function (playerId) {
            API.get('/organization/GetPlayerTrackerLookUp/' + _seasonId + '/' + playerId).then(function (data) {

                $scope._trackerLookup = data;

                $scope.HitterTypeListMultiSelect = global.addItemIsCheckedAndReturnList(data.HITTERTYPE);
                $scope.PreferredPositionListMultiSelect = global.addItemIsCheckedAndReturnList(data.PLAYERPOSITION);
                $scope.EligibleTeamListMultiSelect = global.addItemIsCheckedAndReturnList(data.ELIGIBLETEAM);

                angular.forEach($scope._newPlayer["PreferredPosition"], function (obj, key) {

                    $scope._newPlayer["PreferredPositionIds"].push(parseInt(obj["PositionId"]));

                    angular.forEach($scope.PreferredPositionListMultiSelect, function (objPrfd, keyPrfd) {

                        if (obj.PositionId === objPrfd.Id) {
                            objPrfd.IsChecked = true;
                        }

                    });

                });


                angular.forEach($scope._newPlayer["EligibleTeams"], function (obj, key) {
                    $scope._newPlayer["EligibleTeamIds"].push(parseInt(obj["SeasonTeamId"]));
                    angular.forEach($scope.EligibleTeamListMultiSelect, function (objEli, keyEli) {
                        if (obj.SeasonTeamId === objEli.Id) {
                            objEli.IsChecked = true;
                        }
                    });
                });


                angular.forEach($scope._newPlayer["HitterType"], function (obj, key) {

                    $scope._newPlayer["HitterTypeIds"].push(parseInt(obj["HitterTypeId"]));
                    angular.forEach($scope.HitterTypeListMultiSelect, function (objMulSel, keyMulSel) {

                        if (obj.HitterTypeId === objMulSel.Id) {
                            objMulSel.IsChecked = true;
                        }

                    });

                });

                $("#pTrackerModal").modal("show");
            });
        };

        //var getUserStatusLookup = function () {
        //    API.get('/CommonLookup/GetGeneralLookupJSON/USERSTATUS').then(function (data) {
        //        if (data['USERSTATUS']) {
        //            $scope.userStatusLookup = data['USERSTATUS'];
        //        }
        //    });
        //}
        //getUserStatusLookup();

        var getAgeLevelLookup = function () {
            API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=AGELEVELWITHSPORTS').then(function (data) {
                //if (data['AGELEVEL']) {
                //    $scope.ageLevelLookup = data['AGELEVEL'];
                //}
                if (data['AGELEVELWITHSPORTS']) {
                    $scope.ageLevelLookup = data['AGELEVELWITHSPORTS'];
                }
            });
        }
        getAgeLevelLookup();

        //EligibilityHeader columns
        var getEligibiltyHeaders = function () {
            API.get('/organization/GetOrgEligibilityCriteria/' + _orgId).then(function (data) {
                if (data.Data) {
                    _headerEligibility = [];
                    $scope._eligibilityColumns = [{ field: "", title: "", width: 60 }, { field: "FullName", title: "Player Name", width: 180 }
                       //{ field: "JerseyNumber", title: "#", width: "5%" }
                    ];
                    angular.forEach(data.Data, function (obj, key) {
                        $scope._eligibilityColumns.push({ field: obj.EligibleCriteriaName, title: obj.EligibleCriteriaName, width: 180 });
                        _headerEligibility.push(obj.EligibleCriteriaName);
                    });
                    getEligibilityList();
                }
            });
        }

        //kendo options for season team dropdown
        var getSeasonTeamTemplate = function () {
            $scope.seasonTeamOptions = {
                dataSource: {
                    transport: {
                        read: function (e) {
                            API.get("/organization/GetTeamSelectBySeasonId/" + _seasonId).then(function (data) {
                                if (data.Data) {
                                    $scope._seasonTeamList = data.Data;
                                    $scope._seasonTeamList.unshift({
                                        "SeasonTeamId": -1,
                                        "SeasonTeamName": "All Players",
                                        "RosterPhoto": "",
                                        "SportsId": _sportsID,
                                        "SportsName": "",
                                        "Gender": "M"
                                    });

                                    $scope.showAllSeasonTeams = true;
                                    $scope._search.SeasonTeamId = -1;

                                    //if (data.Data.length > 0) {
                                    //    $scope._search.SeasonTeamId = $scope._seasonTeamList[0]["SeasonTeamId"];
                                    //}
                                    //else {
                                    //    $scope.showAllSeasonTeams = true;
                                    //    $scope._search.SeasonTeamId = -1;
                                    //}

                                    getPlayerList();
                                    getEligibiltyHeaders();
                                    e.success(data.Data);
                                }

                            });
                        }
                    }
                },
                dataTextField: "SeasonTeamName",
                dataValueField: "SeasonTeamId",
                headerTemplate: '<div class="dropdown-header"></div>',
                valueTemplate: function (dataItem) {
                    var img = (dataItem.RosterPhoto !== '') ? dataItem.RosterPhoto : dummyImage;
                    var template = '<img class="img-thumbnail selected-value" src=\"' + img + '\" alt=\"\" /><span>{{dataItem.SeasonTeamName}}</span>';
                    return template;
                },
                template: function (dataItem) {
                    var img = (dataItem.RosterPhoto !== '') ? dataItem.RosterPhoto : dummyImage;

                    var template = '<div class="tracker-select my-team-ko-wrapper clearfix"><span class="k-state-default tracker-tauko my-team-ko-tauko">' +
                        '<img class="img-thumbnail" src=\"' + img + '\" alt=\"\" /></span>' +
                        '<span class="k-state-default tracker-jiu"><h3>{{dataItem.SeasonTeamName}}</h3></span></div>';

                    return template;
                }
            };

        };

        $scope._isShowMembershipCol = true;
        var isEnableMembership = global.getOrgMembershipEnableFlage();
        if (isEnableMembership && isEnableMembership !== '0') {
            $scope._isShowMembershipCol = false;
        }


        //kendo grid player tracker
        var getPlayerList = function () {
            $scope.playerTrackerGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            $scope._pTrackerList = data["PlayerTracker"];
                            return data["PlayerTracker"];
                        },
                        total: function (data) {
                            if (data["Pagination"]) {
                                return data["Pagination"].TotalRecords;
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
                            var requestData = {
                                SeasonId: _seasonId,
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                FilterType: "",
                                OrganizationId: _orgId,
                                Dir: dir,
                                Field: field,
                                SeasonTeamId: $scope._search["SeasonTeamId"] || 0, //($scope.showAllSeasonTeams === true) ? 0 : $scope._search["SeasonTeamId"],
                                PlayerName: $scope._search["PlayerName"]
                            };

                            API.getWithParams("/organization/GetPlayerTracker", requestData, { ShowLoader: true }).then(function (data) {

                                e.success(data);
                            });
                        }
                    },
                    pageSize: 50,
                    serverPaging: true,
                    serverSorting: true
                },
                pageable: {
                    pageSize: 50,
                    pageSizes: [50, 100, 500, 1000, 2000],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                sortable: true,
                columns: [
                    //{
                    //    headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_ptAll' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_ptAll'></label>",
                    //    width: 30
                    //},
                    { field: "", title: "", width: 60 },
                    { field: "PlayerName", title: "Player Name", width: 190, headerTemplate: '<span kendo-tooltip k-content="\'Player Name\'">Player Name</span>' },
                    { field: "UserStatus", title: "Status", width: 60, headerTemplate: '<span kendo-tooltip k-content="\'User Status\'">Status</span>' },
                    { field: "ContractStatus", title: "Contract", width: 75, headerTemplate: '<span kendo-tooltip k-content="\'Contract\'">Contract</span>' },
                    { field: "Gender", title: "Gender", width: 60, headerTemplate: '<span kendo-tooltip k-content="\'Gender\'">Gender</span>' },
                    { field: "BirthDate", title: "Birth Date", width: 85, headerTemplate: '<span kendo-tooltip k-content="\'Birth Date\'">Birth Date</span>' },
                    { field: "PlayerRank", title: "Rank", width: 50, headerTemplate: '<span kendo-tooltip k-content="\'Rank\'">Rank</span>' },
                    { field: "GraduationYear", title: "Graduation", width: 85, headerTemplate: '<span kendo-tooltip k-content="\'Graduation Year\'">Graduation</span>' },
                    { field: "EligibleTeams", title: "Eligible Teams", width: 120, headerTemplate: '<span kendo-tooltip k-content="\'Eligible Teams\'">Eligible Teams</span>' },
                    { field: "PreferredPosition", title: "Positions", width: 80, headerTemplate: '<span kendo-tooltip k-content="\'Preferred Positions\'">Positions</span>' },
                    { field: "MaxAgeGroupName", title: "Highest Level", width: 100, headerTemplate: '<span kendo-tooltip k-content="\'Highest Age Level\'">Highest Level</span>' },
                    { field: "Evaluation", title: "Eval", width: 45, headerTemplate: '<span kendo-tooltip k-content="\'Evaluation\'">Eval</span>' },
                    { field: "", title: "Docs", width: 60, headerTemplate: '<span kendo-tooltip k-content="\'User Documents\'">Docs</span>' },
                    { field: "", title: "Notes", width: 75, headerTemplate: '<span kendo-tooltip k-content="\'Notes\'">Notes</span>' },
                    {
                        field: "",
                        title: "Membership",
                        width: 100,
                        headerTemplate: '<span kendo-tooltip k-content="\'Membership\'">Membership</span>',
                        hidden: $scope._isShowMembershipCol
                    },
                    { field: "", title: "Action", width: 120 }
                ],
                rowTemplate: function (dataItem) {
                    var profileImg = dataItem.UserProfileImage + '?d=' + new Date();
                    if (dataItem.UserProfileImage == null || dataItem.UserProfileImage === "") {
                        profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
                    }
                    if (dataItem['Evaluation'] !== undefined && dataItem['Evaluation'] !== null) {
                        dataItem['Evaluation'] = Math.round(dataItem['Evaluation'] * 100) / 100;
                    }
                    var showJerseyNoLink = false;
                    var showLink = false;
                    var addBlank = false;
                    if (dataItem.SeasonTeamId != null && dataItem.SeasonTeamId != 0 && dataItem.JerseyNumber != null && dataItem.JerseyNumber != '' && dataItem.JerseyNumber != '') {
                        showJerseyNoLink = true;
                    } else if (dataItem.SeasonTeamId != null && dataItem.SeasonTeamId != 0) {
                        showLink = true;
                    }
                    else if (dataItem.SeasonTeamId != null && dataItem.SeasonTeamId != 0 && dataItem.SeasonTeamId != '' || dataItem.JerseyNumber != null || dataItem.JerseyNumber != '' || dataItem.JerseyNumber != 0) {
                        addBlank = true;
                    }
                    var template =
                    "<tr class='assignment-table-row1 coach-details-tbl k-master-row'>" +
                    //"<td><input type='checkbox' class='k-checkbox' style='margin-left: 6px;' id='chk_pt{{dataItem.PlayerId}}' /><label class='k-checkbox-label' for='chk_pt{{dataItem.PlayerId}}'></label></td>" +
                    "<td style='padding: 5px !important;'><img style='max-width:45px;' class='img-thumbnail' src='" + profileImg + "' alt=''/></td>" +
                    //"<td class='align-left'><div class='hover-link' ng-click='getPlayerPublicProfile(" + dataItem.UserId + ")'>{{dataItem['PlayerName']}}</div>" +
                    "<td class='align-left'>" +
                        "<div class='clearfix'>" +
                            "<span class='hover-link pull-left' style='font-size:15px;' ng-click='getPlayerPublicProfile(" + dataItem.UserId + ")'>{{dataItem['PlayerName']}}</span>" +
                            "<span class='pull-right' ng-if='dataItem.HasProfileVideo' ng-click='VideoSliderOpen(dataItem.UserId)'><i class='fa fa-fw fa-film'></i></span>" +
                            "<span class='pull-right' ng-if='dataItem.HasProfileImage' ng-click='ImageSliderOpen(dataItem.UserId)'><i class='fa fa-fw fa-picture-o'></i></span>" +
                       "</div>" +
                    "<div style='font-size:12px' class='fs-12' ng-repeat='itmS in dataItem.SeasonTeams track by $index'>" +
                    "({{itmS.SeasonTeamName}}) - " +
                    "<a ng-click='setJerseyNumber(itmS.SeasonTeamName,itmS.SeasonTeamId,dataItem.PlayerId,itmS.JerseyNumber,dataItem.PlayerName)'> <u># {{itmS.JerseyNumber}} </u></a>" +
                    "</div></td>" +
                    "<td><span class='hover-link  fs-12' ng-click='_changeUserStatus(dataItem)'>{{dataItem['UserStatus']}}</span></td>" +
                    "<td><span class='hover-link fs-12' ng-click='_viewPlayerContract(dataItem.UserId, dataItem.PlayerName, dataItem.BirthDate)'>{{dataItem['ContractStatus']?dataItem['ContractStatus']:'None'}}</span></td>" +
                    "<td class='fs-12'>{{dataItem['Gender']}}</td>" +
                    "<td class=' fs-12'>{{dataItem.BirthDate | date:'MM/dd/yyyy':'UTC' }} ({{dataItem.BirthDate | date:'MM/dd/yyyy':'UTC' | age }} yrs)</td>" +
                    "<td class=' fs-12'>"+
                        "<div ng-if='dataItem.PlayerRank' class='hover-link' ng-click='openPlayerRank(dataItem.PlayerId,dataItem.PlayerRank)'><u>{{dataItem.PlayerRank}}</u></div>" +
                        "<div ng-if='!dataItem.PlayerRank' class='hover-link' ng-click='openPlayerRank(dataItem.PlayerId,dataItem.PlayerRank)'>Add</div>" +
                    "</td>" +
                    "<td class=' fs-12'>{{dataItem['GraduationYear']}}</td>" +
                    "<td><span ng-repeat='t in dataItem.EligibleTeams track by $index' class=' fs-12'>{{t['TeamName']}}{{$last?'':', '}}</span></td>" +
                    "<td><span ng-repeat='t in dataItem.PreferredPosition track by $index' class=' fs-12'>" +
                    "{{(t['ShortName'] == 'B1')?'1B':(t['ShortName'] == 'B2')?'2B':(t['ShortName'] == 'B3')?'3B':t['ShortName']}}{{$last?'':', '}}</span></td>" +
                   "<td class=' fs-12'>{{dataItem['MaxAgeGroupName']}}</td>" +
                    "<td class=' fs-12'>{{dataItem['Evaluation'] | number:2}}</td>" +
                    "<td class=' fs-12'><span ng-show='dataItem.NumberofDocShared>0'><i class='fa fa-file-text-o' ng-click='_viewUserDocList(dataItem.PlayerId)' title='View document list'> ({{dataItem.NumberofDocShared}})</i></span></td>" +
                    "<td class='fs-12'>" +
                        "<a class='hover-link'>  <div  ng-click='_viewNotes(dataItem.Notes,dataItem.PlayerId)'><span>Notes</span> <span ng-show='dataItem.NotesCount>0'>({{dataItem.NotesCount>9?'9+':dataItem.NotesCount}})</span></div></a>" +
                    "</td>"+
                     "<td class=' fs-12' ng-show='!_isShowMembershipCol'>" +
                        "<span ng-if='dataItem.OrgMembershipFeeCategoryId>0' class='hover-link' ng-click='addEditMembership(dataItem)'>{{dataItem.MembershipFeeCategoryShortName}}</span>" +
                        "<span ng-if='!dataItem.OrgMembershipFeeCategoryId' class='hover-link' ng-click='addEditMembership(dataItem)'><span style='color:gray;'><u> Non member</u></span></span>" +
                    "</td>" +

                    "<td style='text-align:center;' class=' fs-12'><i class='fa fa-pencil' ng-click='_editPlayerTracker(dataItem.PlayerId)' title='Edit' style='min-width:72px'> Edit</i>" +
                    "<i class='fa fa-trash' ng-click='_removePlayerFromSeason(dataItem.PlayerId)' title='Remove' style='min-width:72px'> Remove</i></td>" +
                    "</tr>";
                    return template;
                }
            }
        };

        var callBackFunction = function () {

            $scope.trackerGrid.dataSource.read();
        };

        //Org Membership
        $scope.addEditMembership = function (params) {
           // console.log(JSON.stringify(params));
            if (params) {
                var member = {
                    OrgMembershipRegistrationId: params.OrgMembershipRegistrationId,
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
                };
                $scope.$broadcast("OrgMembershipRegistrationForm", member, callBackFunction);
            }
            else {
                // $scope.$broadcast("OrgMembershipRegistrationForm");
            }
        }

        //Move to group
        /*var selectedPlayersShowInSlider = [];
        $scope.selectedPlayersShowInSlider = [];
        var getSelectedPlayer = function () {
            var len = $scope._pTrackerList.length;
            selectedPlayersShowInSlider = [];
            for (var i = 0; i < len; i++) {
                if ($('#chk_pt' + $scope._pTrackerList[i].PlayerId).prop('checked')) {
                    selectedPlayersShowInSlider.push($scope._pTrackerList[i]);
                }
            }
            $scope.selectedPlayersShowInSlider = selectedPlayersShowInSlider;
        };
        $scope.selectAllPlayers = function () {
            var len = $scope._pTrackerList.length;
            if ($('#chk_ptAll').prop('checked')) {
                for (var i = 0; i < len; i++) {
                    $('#chk_pt' + $scope._pTrackerList[i].PlayerId).prop('checked', true);
                }
            }
            else {
                for (var i = 0; i < len; i++) {
                    $('#chk_pt' + $scope._pTrackerList[i].PlayerId).prop('checked', false);
                    $('#chk_pt' + $scope._pTrackerList[i].PlayerId).removeAttr('checked');
                }
            }
        }*/
        ///player video section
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
           // console.log(rank);
            $scope.playerIdForRank = playerId;
            $scope.playerRank = rank;
            if (rank===null) {
                $scope.playerRank = 1;
            } 
            global.slideModalShow('#setRank', '.page-header', 'XS');
            //savePlayerRank(playerId, $scope.PlayerRank);
        }
        $scope._savePlayerRank = function () {
            savePlayerRank($scope.playerIdForRank, $scope.playerRank);
        }
        var savePlayerRank = function (playerId, playerRank) {
            var PlayerRankUpdateModel = {};
            PlayerRankUpdateModel.PlayerId = playerId;
            PlayerRankUpdateModel.PlayerRank = playerRank;
            API.post('/orgplayer/OrgPlayerRankUpdate', PlayerRankUpdateModel, { ShowLoader: true }).then(function (data) {
                try {
                    $scope.trackerGrid.dataSource.read();
                    $scope.eligibilityGrid.dataSource.read();
                    global.slideModalShow('#setRank', '.page-header', 'S');
                    $('#setRank.popupSlide').removeAttr('size');
                } catch (ex) {
                }
            });
        };

        $scope._noteList = [];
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

        $scope._viewNotes = function (notes, playerId) {
            $scope.playerNotes.Notes = notes;
            $scope.playerNotes.playerId = playerId;
            getNoteList(playerId);
            global.slideModalShow('#PlayerTrackerNoteSlider', '.page-header', 'S');
        };


        $scope.saveNotes = function () {
            API.post('/orgplayer/OrgPlayerNotesUpdate', JSON.stringify($scope.playerNotes)).then(function (data) {
                try { $scope.trackerGrid.dataSource.read(); } catch (ex) { }
                $scope.PlayerTrackerNoteSliderCloseBtn();
            });
        };
        $scope.PlayerTrackerNoteSliderCloseBtn = function () {
            global.slideModalShow('#PlayerTrackerNoteSlider', '.page-header', 'S');
            $('#PlayerTrackerNoteSlider.popupSlide').attr('size', '');
        }
        $scope.PlayerTrackerNoteSliderCompExp = function () {
            global.slideModalMinMax('#PlayerTrackerNoteSlider', '.page-header', 'S');
        }
        $scope.callFromChildFun = function () {
            try { $scope.trackerGrid.dataSource.read(); } catch (ex) { }
            try { $scope.eligibilityGrid.dataSource.read(); } catch (ex) { }
        }
        var reloadGrids = function () {
            if ($scope._search['SeasonTeamId'] !== undefined) {
                try { $scope.trackerGrid.dataSource.read(); } catch (ex) { }
                try { $scope.eligibilityGrid.dataSource.read(); } catch (ex) { }
            }
        };
        $scope._editPlayerTracker = function (playerId) {
            $scope._newPlayer = {};
            $scope._newPlayer = global.getMatchedPropertyByProperty($scope._pTrackerList, 'PlayerId', playerId, null);
            $scope._newPlayer.SeasonId = _seasonId;
            $scope._newPlayer["PreferredPositionIds"] = [];
            $scope._newPlayer["HitterTypeIds"] = [];
            $scope._newPlayer["EligibleTeamIds"] = [];
            getPlayerTrackerLookUp(playerId);
            global.slideModalShow('#EditPlayerInfoInPlayerTracker', '.page-header', 'S');
        }
        $scope.EditPlayerInfoInPlayerTrackerCloseBtn = function () {
            global.slideModalShow('#EditPlayerInfoInPlayerTracker', '.page-header', 'S');
            $('#EditPlayerInfoInPlayerTracker.popupSlide').attr('size', '');
        }
        $scope.EditPlayerInfoInPlayerTrackerCompExp = function () {
            global.slideModalMinMax('#EditPlayerInfoInPlayerTracker', '.page-header', 'S');
        }
        $scope._savePlayerTracker = function () {
            var savePlayer = {
                SeasonId: _seasonId,
                PlayerId: $scope._newPlayer["PlayerId"],
                //JerseyNumber: $scope._newPlayer["JerseyNumber"],
                //ContractStatus: $scope._newPlayer["ContractStatusId"],
                UserStatusId: $scope._newPlayer["UserStatusId"],
                //AvailableId: $scope._newPlayer["AvailableId"],
                EligibleTeams: global.getListWithIdsByCheckIsCheckedTrue($scope.EligibleTeamListMultiSelect, mapper),
                PreferredPositions: global.getListWithIdsByCheckIsCheckedTrue($scope.PreferredPositionListMultiSelect, mapper),
                HitterTypes: global.getListWithIdsByCheckIsCheckedTrue($scope.HitterTypeListMultiSelect, mapper),
                //Evaluation: $scope._newPlayer["Evaluation"]
                MaxAgeGroupId: $scope._newPlayer["MaxAgeGroupId"]
            }
            API.post("/organization/saveplayertracker", JSON.stringify(savePlayer)).then(function (data) {
                try { $scope.trackerGrid.dataSource.read(); } catch (e) { }
                //  $('#pTrackerModal').modal('hide');
                global.slideModalShow('#EditPlayerInfoInPlayerTracker', '.page-header', 'S');
                $('#EditPlayerInfoInPlayerTracker.popupSlide').attr('size', '');
            });
        }
        $scope.OnSeasonTeamChange = function (param) {
            if (param === 'clear') {
                $scope._search.PlayerName = '';
            }
            reloadGrids();
        }
        getSeasonTeamTemplate();
        // setSelectOptions();
        $scope._removePlayerFromSeason = function (playerId) {
            if (confirm("Do you want to remove the player from this season?")) {
                API.delete('/orgplayer/SeasonPlayerRemove/' + _seasonId + '/' + playerId).then(function (data) {
                    try { $scope.trackerGrid.dataSource.read(); } catch (e) { }
                });
            }
        };
        $scope._userDocList = [];
        $scope._previewImgURL = '';
        var getUserDocuments = function (playerId) {
            API.get('/Organization/GetOrgPlayerDocs/' + playerId).then(function (data) {
                $scope._userDocList = data;
            });
        }
        $scope._viewUserDocList = function (playerId) {
            getUserDocuments(playerId);
            global.slideModalShow('#UserDocumentInPlayerTracker', '.page-header', 'S');
        }
        $scope.UserDocumentInPlayerTrackerCloseBtn = function () {
            global.slideModalShow('#UserDocumentInPlayerTracker', '.page-header', 'S');
            $('#UserDocumentInPlayerTracker.popupSlide').attr('size', '');
        }
        $scope.UserDocumentInPlayerTrackerCompExp = function () {
            global.slideModalMinMax('#UserDocumentInPlayerTracker', '.page-header', 'S');
        }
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
        }

        $scope._previewImageDoc = function (imgURL) {
            $scope._previewImgURL = imgURL;
            // $('#previewImgModal').modal('show');
            global.slideModalShow('#DocumentPreviewImgInPlayerTracker', '.page-header', 'S');
        }

        $scope.DocumentPreviewImgInPlayerTrackerCloseBtn = function () {
            global.slideModalShow('#DocumentPreviewImgInPlayerTracker', '.page-header', 'S');
            $('#DocumentPreviewImgInPlayerTracker.popupSlide').attr('size', '');
        }

        $scope.DocumentPreviewImgInPlayerTrackerCompExp = function () {
            global.slideModalMinMax('#DocumentPreviewImgInPlayerTracker', '.page-header', 'S');
        }

        //kendo options for player tracker list eligibility tab
        var getEligibilityList = function () {
            $scope.eligibilityGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["Player"] || [];
                        },
                        total: function (data) {

                            if (data && data["Pagination"]) {
                                return data["Pagination"].TotalRecords;
                            } else {
                                return 0;
                            }

                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var requestData = {
                                seasonId: _seasonId,
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                FilterType: "",
                                organizationId: _orgId,
                                Dir: dir,
                                Field: field,
                                seasonTeamId: $scope._search["SeasonTeamId"] || 0,
                                PlayerName: $scope._search["PlayerName"]
                            };

                            if ($scope.isEligibility) {

                                API.getWithParams('/organization/GetPlayerTrackerEligibility', requestData).then(function (data) {
                                    e.success(data);
                                });

                            } else {

                                e.success([]);

                            }

                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                sortable: true,
                columns: $scope._eligibilityColumns,
                rowTemplate: function (dataItem) {

                    //console.log(dataItem);

                    var profileImg = dataItem.UserProfileImage + '?d=' + new Date();
                    if (dataItem.UserProfileImage == null || dataItem.UserProfileImage === "") {
                        profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
                    }
                    var template = '';
                    template += "<tr class='assignment-table-row1 coach-details-tbl k-master-row'>" +
                        "<td style='padding: 5px !important;width:160px;'><img class='img-thumbnail' style='max-width:45px;' src='" + profileImg + "' alt=''/></td>" +
                        "<td class='align-left' style='width:180px'>" +
                       //"<div class='hover-link' ng-click='getPlayerPublicProfile(" + dataItem.UserId + ")'>{{dataItem.FullName}}</div>" +
                       "<div class='clearfix'>" +
                            "<span class='hover-link pull-left' ng-click='getPlayerPublicProfile(" + dataItem.UserId + ")'>{{dataItem.FullName}}</span>" +
                            //"<span class='pull-right' ng-if='dataItem.HasProfileVideo' ng-click='VideoSliderOpen(dataItem.UserId)'><i class='fa fa-fw fa-film'></i></span>" +
                            //"<span class='pull-right' ng-if='dataItem.HasProfileImage'><i class='fa fa-fw fa-picture-o'></i></span>" +
                       "</div>" +
                        "<div style='font-size:12px' class='fs-12' ng-repeat='itmS in dataItem.SeasonTeams track by $index'>" +
                        "({{itmS.SeasonTeamName}}) - " +
                        "<a ng-click='setJerseyNumber(itmS.SeasonTeamName,itmS.SeasonTeamId,dataItem.PlayerId,itmS.JerseyNumber,dataItem.FullName)'><u> # {{itmS.JerseyNumber}} </u></a>" +
                        "</div>" +

                        "</td>";
                    // "<td class='fs-12'> <span>#</span> {{dataItem.JerseyNumber}}</td>";
                    for (var i = 0; i < _headerEligibility.length; i++) {
                        template += "<td class=' fs-12'>{{dataItem.Eligibility['" + _headerEligibility[i] + "']}}</td>";
                    }
                    template += "</tr>";
                    return template;
                }
            }
        };

        //User status - start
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
        }
        getUserStatusLookup();

        $scope._changeUserStatus = function (player) {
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
                API.post('/orgplayer/StatusUpdate', JSON.stringify(obj)).then(function (data) {
                    try { $scope.trackerGrid.dataSource.read(); } catch (e) { }
                    global.slideModalShow('#userStatusSlider', '.page-header', 'S');
                });
            }
        };

        $scope.userStatusSliderCloseBtn = function () {
            global.slideModalShow('#userStatusSlider', '.page-header', 'S');
            $('#MoveToSeasonSlider.popupSlide').attr('size', '');
        };

        $scope.userStatusSliderCompExp = function () {
            global.slideModalMinMax('#userStatusSlider', '.page-header', 'S');

        };

        $scope.getEligibilityList = function () {
            $scope.isEligibility = true;
            $scope.eligibilityGrid.dataSource.read();            
        };

        //User status - end

        //Player contract common module
        $scope._viewPlayerContract = function (userId, name, birthDate) {
            if (userId) {
                $scope.$broadcast('openPlayerContract', { UserId: userId, FullName: name, BirthDate: birthDate });
            }
        }

        $scope.$on('reloadGridAfterContractUpdate', function (event) {
            try { $scope.trackerGrid.dataSource.read(); } catch (ex) { }
        });

        //sliderbar close and expand
        $scope.PublicProfileCloseBtn = function () {
            global.slideModalShow('#PublicProfile', '.page-header');
        }

        $scope.PublicProfileCompExp = function () {
            global.slideModalMinMax('#PublicProfile', '.page-header');
        }

        //   setJerseyNumber(dataItem.SeasonTeamName, dataItem.SeasonTeamId, dataItem.PlayerId, dataItem.JerseyNumber)
        var pId = 0;
        var sTeamId = 0;
        $scope.setJerseyNumber = function (SeasonTeamName, SeasonTeamId, PlayerId, JerseyNumber, PlayerName) {

            $scope.TeamName = SeasonTeamName;
            $scope.JerseyNumber = JerseyNumber;
            pId = PlayerId;
            sTeamId = SeasonTeamId;
            $scope.PlayerName = PlayerName;
            global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');

        };


        $scope.SetJerseyNumberCloseBtn = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
            $('#SetJerseyNumber.popupSlide').removeAttr('size');

        };

        $scope.SetJerseyNumberCompExp = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalMinMax('#SetJerseyNumber', '.page-header');
        };

        $scope._saveJerseyNumber = function () {
            saveJerseyNumber(pId, sTeamId);
        }

        var saveJerseyNumber = function (playerId, seasionTeamId) {
            var SeasonTeamJerseyUpdateModel = {};
            SeasonTeamJerseyUpdateModel.PlayerId = playerId;
            SeasonTeamJerseyUpdateModel.SeasonTeamId = seasionTeamId;
            SeasonTeamJerseyUpdateModel.JerseyNumber = $scope.JerseyNumber;
            SeasonTeamJerseyUpdateModel.OrganizationId = _orgId;
            API.post('/CoachProfile/SeasonTeamJerseyUpdate', SeasonTeamJerseyUpdateModel, { ShowLoader: true }).then(function (data) {


                try {

                    $scope.trackerGrid.dataSource.read();
                    $scope.eligibilityGrid.dataSource.read();
                    global.slideModalShow('#SetJerseyNumber', '.page-header', 'S');
                    $('#SetJerseyNumber.popupSlide').removeAttr('size');
                } catch (ex) {

                }

            });

        };

        $(window).resize(function () {
            var winHeight = $(window).height(),
                winWidth = $(window).width(),
                slideWidth;
            $('.popupSlide').each(function (elem) {
                size = $(this).attr('size');
                if (size == 'L') {
                    slideWidth = '95%';
                } else if (size == 'M') {
                    slideWidth = '75%';
                } else {
                    slideWidth = '50%';
                }

                if ($(this).find('.expandcompress i.fa').hasClass('fa-expand')) {
                    $(this).css({ 'width': slideWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'height': winHeight, 'width': 100 + '%' });
                } else {
                    $(this).css({ 'width': winWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'width': winWidth, 'height': winHeight });
                }
            });
        });

    }]);

})(angular.module('AdminCoachModuleSPA'));