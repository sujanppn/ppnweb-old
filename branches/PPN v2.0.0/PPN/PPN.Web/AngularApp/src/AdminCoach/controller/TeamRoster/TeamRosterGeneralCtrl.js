
(function (module) {

    // General - used as default roster if no specific sports roster found
    module.controller('TeamRosterGeneralCtrl', ['$scope', 'API', 'FileReaderJS', '$compile', '$location', 'dialogService', '$rootScope','$window',
        function ($scope, API, FileReaderJS, $compile, $location, dialogService, $rootScope, $window) {

            var path;
            var _seasonTeamId;
            path = $location.search();

            $scope.tooltipTrigger = 'hover';
            $scope.isMobNTab = false;
            var isMobNTab = window.global.isTabOrMobile;

            if (isMobNTab) {
                $scope.isMobNTab = true;
                $scope.tooltipTrigger = 'click';
            }

            if (path !== null && typeof path.seasonTeamId !== 'undefined') {
                _seasonTeamId = path.seasonTeamId;
            }
            var _orgId = 0;
            var isPrintPage = false;

            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }
            else {
                location.assign(baseURL + '/admin-c#/organization?orgid=0');
            }

            if (window.location.href.indexOf('teamrostergeneralprint') > -1) {
                isPrintPage = true;
            }

            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
                $scope._sportsName = localStorage._OrgSportsName;
            }

            /************************* Season Team Section *****************************/

            var dummyTeamLogoURL = baseURL + '/Content/images/dummy-team-img.jpg';
            $scope.dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
            $scope.editMode_SeasonTeam = false;
            $scope._rosterPositionList = [];
            $scope._rosterLookup = {};
            $scope._lineupCard = {};
            $scope._printLineupCard = [];
            $scope._printSubstituteCard = [];
            var lineupCount = 11;
            var notifyCoachList = [];
            $scope.seasonSponsorsOption = [];

            $scope._orgRosterPositionList = [];
            $scope._OrgCoachConfigListPrint = [];

            var mapper = {
                Id: 'Id',
                Value: 'Value'
            };

            $scope._roster = [];
            $scope._orderBy = {
                forAvailablePlayers: 'UserFullName',
                forRoster: 'UserFullName',
                listForAvailablePlayers: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'LastPosition', Label: 'Position' }, { Value: 'LastSeasonTeamName', Label: 'Team' }],
                listForRoster: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'PlayerPosition', Label: 'Position' }, { Value: 'SeasonTeam', Label: 'Team' }]
            };
            var tempPositions = [];
            $scope.rosterSubmitButtonText = 'Submit';
            var isOrgAdmin = false;
            $scope.isOrgAdmin = false;
            try {
                var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                var currentOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(_orgId), null);
                if (currentOrg['RoleName'] === 'Org_Admin' || currentOrg['RoleName'] === 'Org_Executive') {
                    $scope.rosterSubmitButtonText = 'Approve';
                    isOrgAdmin = true;
                    $scope.isOrgAdmin = true;
                }
            } catch (e) {
                //console.log('Permission denied.');
            }

            //Pre-defined roster position holders
            $scope._rp = {};
            var positionLookup = [];

            function initializeLineupCards() {
                // Starting Lineup => SL
                $scope._lineupCard = {
                    SL1: [],
                    SL2: [],
                    SL3: [],
                    SL4: [],
                    SL5: [],
                    SL6: [],
                    SL7: [],
                    SL8: [],
                    SL9: [],
                    SL10: [],
                    SL11: []
                };
            };
            initializeLineupCards();

            $scope.toggleEditSeasonTeam = function () {
                $scope.editMode_SeasonTeam = (!$scope.editMode_SeasonTeam);
                global.slideModalShow('#teamRosterEdit', '.page-header');
            };

            function displayCoach(title) {
                return;
                var element = $('#' + title);
                $.get(baseURL + '/Components/Organization/PartialViews/' + title + '.html?d=' + (new Date()).getMilliseconds()).success(function (data) {
                    element.html('');
                    element.append(data);
                    $compile(element.contents())($scope);
                    $scope.$apply();
                });
            }

            var mapSponsorList = function () {
                $scope._seasonTeam.SponsorIds = [];
                for (var i = 0; i < $scope._seasonTeam.SeasonSponsorJSON.length; i++) {
                    $scope._seasonTeam.SponsorIds.push($scope._seasonTeam.SeasonSponsorJSON[i].Id);
                }

                var data = global.comapreListWithMapperAndReturnList($scope.seasonSponsorsOption, $scope._seasonTeam.SponsorIds, mapper);
                $scope.seasonSponsorsOption = data;
            }

            var renderRosterPositionHtml = function () {
                var html = '';

                var ps = $scope._rosterPositionList;
                var length = ps.length;
                var j = 1;
                for (var i = 0; i < length; i++) {

                    html +=
                        '<div class="pinnBox teamRosterGeneralPinnBox col-xs-6 col-md-4">' +
                        '<div class="playerDataHolder">' +
                        '<h5>' + ps[i].PositionName + '</h5>' +
                        '<ul ng-sortable="_rosterPositionConfig(\'' + ps[i].ShortName + '\')" position="' + ps[i].ShortName + '">' +
                        '<li ng-repeat="p in _rp[\'' + ps[i].ShortName + '\'] track by $index" id="rp-{{p[ShortName]}}-{{p.PlayerId}}" playerid="{{p.PlayerId}}" kendo-tooltip k-content="tooltipContent(p)" k-auto-hide="true">' +
                        '<div class="playerHolder profile-player-box importantPlayer clearfix">' +
                        '<div class="pull-left">' +
                        '#{{p.JerseyNumber}} {{p.DisplayName}}' +
                        '</div>' +
                        '<i class="fa fa-times js-remove"></i>' +
                        '<div class="clearfix"></div>' +
                        '</div>' +
                        '</li>' +
                        '</ul>' +
                        '</div>' +
                        '<div class="pinHolder"></div>' +
                        '</div>'

                    if (j % 2 == 0) {
                        html += '<div class="clearfix visible-xs visible-sm"></div>';
                    }
                    if (j % 3 == 0) {
                        html += '<div class="clearfix hidden-xs hidden-sm "></div>';
                    }
                    j++;
                }

                var element = $('#roster-positions');
                element.html('');
                element.append(html);
                $compile(element.contents())($scope);

            };

            //Get all data for this season team
            var getSeasonTeam = function () {
                API.get('/organization/GetSeasonTeamDetails/' + _seasonTeamId, { ShowLoader: true }).then(function (data) {
                    //console.log('GetSeasonTeamDetails');
                    //console.log(data);
                    $scope._seasonTeam = data.OrgSeasonTeam;
                    if ($scope._seasonTeam.RosterStatus !== undefined && $scope._seasonTeam.RosterStatus !== null) {
                        $scope._seasonTeam.RosterStatus = $scope._seasonTeam.RosterStatus.toLowerCase();
                    }
                    $scope._availablePlayers = data.OrgPlayerConfigList;
                    $scope._coaches = {
                        HC: {}, //Head coach
                        AC: [], //Assistant coaches
                        RC: {}, //Regional coach
                        TM: {} //Team Manager
                    };
                    $scope._rp = {};
                    initializeLineupCards();

                    angular.copy(data["OrgCoachConfigList"], notifyCoachList);

                    $scope._teamCoaches = data["OrgCoachConfigList"];

                    $scope._OrgCoachConfigListPrint = data["OrgCoachConfigList"];

                    if ($scope._seasonTeam.RosterPhoto != null && $scope._seasonTeam.RosterPhoto != '') {
                        $scope.teamLogo = $scope._seasonTeam.RosterPhoto + '?lastmodified=' + Date.now();
                    }
                    else {
                        $scope.teamLogo = dummyTeamLogoURL;
                    }

                    $scope._rosterPositionList = data["OrgSportWisePositionList"];

                    for (var i = 0; i < $scope._rosterPositionList.length; i++) {
                        $scope._rp[$scope._rosterPositionList[i].ShortName] = [];
                        tempPositions.push($scope._rosterPositionList[i].ShortName);
                    }
                    //console.log($scope._rosterPositionList);

                    $scope._roster = data["OrgSeasonRosterPlayerList"];

                    $scope._orgRosterPositionList = data["OrgRosterPositionList"];

                    angular.forEach(data["OrgRosterPositionList"], function (obj, key) {

                        if ($.inArray(obj.ShortName, tempPositions) !== -1) {
                            var pos = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', obj['ShortName'], null);
                            obj['PositionNumber'] = pos['PositionNumber'];

                            //Changes
                            $scope._rp[obj.ShortName].push(obj);
                        }

                    });

                    setTimeout(function () {
                        angular.forEach($scope._roster, function (obj, key) {
                            $('#player-' + obj.PlayerId).css("background-color", "#F2F2F2");
                        });
                    }, 2000);

                    mapSponsorList();

                    var tempPositionShortName = '';
                    angular.forEach(data['LineUpCardList'], function (obj, key) {
                        tempPositionShortName = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'PositionId', obj.PositionId, 'ShortName');
                        obj.ShortName = tempPositionShortName;
                        if (!obj.IsSubstitute) {
                            try {
                                $scope._lineupCard['SL' + obj['LineUpNumber']].push(obj);
                                $scope._printLineupCard.push(obj);
                            } catch (ex) {

                            }

                        }
                        setTimeout(function () {
                            $("#rp-" + tempPositionShortName + "-" + obj.PlayerId).css("border-left", "3px solid #FF8C21");
                        }, 1000);
                    });

                    renderRosterPositionHtml();

                    //Approve,Submit or Disapprove
                    //if (isOrgAdmin) {
                    //    if ($scope._seasonTeam.RosterStatus === 'approved') {
                    //        $scope.rosterSubmitButtonText = "Approve"; //'Allow Roster Change';
                    //    }
                    //    else {
                    //        $scope.rosterSubmitButtonText = 'Approve';
                    //    }
                    //}

                    if (isPrintPage) {
                        setTimeout(function () {
                            window.print();
                            setTimeout(window.close, 100);
                        }, 3000);
                    }
                });
            };

            var loadLookUpList = function (isInit) {
                API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=PLAYINGCATEGORY,ORGSPONSER', false)
                    .then(function (data) {
                        //console.log('rosterLookup');
                        //console.log(data);
                        $scope._rosterLookup = data;

                        $scope.seasonSponsorsOption = global.addItemIsCheckedAndReturnList($scope._rosterLookup.ORGSPONSER);

                        if (isInit) {
                            getSeasonTeam();
                        }
                    });
            };

            $scope._saveSeasonTeam = function () {

                var saveObj = {
                    SeasonTeamId: _seasonTeamId,
                    SeasonTeamName: $scope._seasonTeam.SeasonTeamName,
                    TeamColor: $scope._seasonTeam.TeamColor,
                    RosterPhoto: $scope._seasonTeam.RosterPhoto,
                    PlayingCategoryId: $scope._seasonTeam.PlayingCategoryId,
                    SponsorList: global.getListWithIdsByCheckIsCheckedTrue($scope.seasonSponsorsOption, mapper),
                    League: $scope._seasonTeam.League,
                    Gender: $scope._seasonTeam.Gender
                }

                if ($scope.croppedImage.length > 500) {
                    saveObj.RosterPhoto = $scope.croppedImage.substring($scope.croppedImage.indexOf('base64') + 7);
                }
                else {
                    saveObj.RosterPhoto = '';
                }

                if ($scope.editMode_SeasonTeam) {
                    API.post('/organization/SaveOrganizationSeasonTeam', JSON.stringify(saveObj)).then(function (data) {
                        getSeasonTeam();
                        $scope.editMode_SeasonTeam = false;
                    });
                }
            };

            $scope.seasonSponsorsOption = {
                placeholder: "Select sponsors..",
                dataTextField: "Value",
                dataValueField: "Id",
                valuePrimitive: true,
                autoBind: false,
                dataSource: {
                    serverFiltering: false,
                    transport: {
                        read: function (e) {
                            e.success($scope._rosterLookup.ORGSPONSER);
                        }
                    }
                }
            }

            // Team logo
            $scope.img = '';
            $scope.croppedImage = '';
            $scope.uploadImage = function () {

                if ($scope.croppedImage.length > 500) {
                    $scope.teamLogo = $scope.croppedImage;
                }
            }

            var handleFileSelect = function (evt) {
                var file = evt.currentTarget.files[0];
                if (window.FileReader) {
                    var reader = new FileReader();
                    reader.onload = function (evt) {
                        $scope.$apply(function ($scope) {
                            $scope.img = evt.target.result;
                        });
                    };
                    reader.readAsDataURL(file);
                }
                else {
                    //For safari and lower browsers
                    FileReaderJS.convertToBase64String($upload, file, $scope, 'img');
                }
            };

            angular.element(document.querySelector('#fileInput')).on('change', handleFileSelect);

            $('#teamLogoModel').on('show.bs.modal', function () {
                $scope.img = '';
                $scope.croppedImage = '';
                $scope.$apply();
            });

            loadLookUpList(true);

            /************************* Coach Section *****************************/

            $scope._orgCoaches = [];
            $scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };
            $scope._search = { HC: '', AC1: '', AC2: '', RC: '', TM: '', SP: '' };

            /*
            function setEmptyCoachTemplate(type) {
                var element = $('#' + type);
                var template = '<div ng-click="_getCoachList(' + "'" + type + "'" + ')"><div class="rost-img-wrapper"><img src="Content/assets/images/adduser.png"> </div></div>';
                element.html('');
                element.append(template);
                $compile(element.contents())($scope);
            };
    
            $scope._getCoachList = function (type) {
                $scope._orgCoaches = [];
                if (_orgId === undefined || _orgId === '') {
                    return;
                }
                else {
                    if (type === 'HC' || type === 'RC' || type === 'AC0' || type === 'AC1' || type === 'TM') {
                        API.get('/Organization/GetOrgCoaches/' + _orgId + '/' + _seasonTeamId + '/0/1/1').then(function (data) {
                            $scope._orgCoaches = data["OrganizationCoaches"];
                            $('#' + type + 'Modal').modal('show');
                        });
                    }
                }
            };
    
            $scope._saveCoach = function (coach, type) {
                if (coach !== null) {
                    var coachObj = {
                        SeasonTeamId: 0,
                        TeamCoachId: 0,
                        CoachId: 0,
                        CoachTitle: ''
                    }
    
                    if (!coach.UserProfileImage) {
                        coach.UserProfileImage = $scope.dummyUserPhoto;
                    }
    
                    if (type === 'HC' || type === 'RC' || type === 'TM') {
    
                        coachObj = {
                            SeasonTeamId: _seasonTeamId,
                            TeamCoachId: 0,
                            CoachId: coach.CoachId,
                            CoachTitle: type
                        }
                        notifyCoachList.push(coach);
                        API.post('/organization/saveseasonteamcoach', JSON.stringify(coachObj)).then(function (data) {
                            //console.log(coach);
                            angular.copy(coach, $scope._coaches[type]);
                            $scope._coaches[type].TeamCoachId = data.ReturnPrimaryID;
                            if (type === 'HC') {
                                $scope._seasonTeam.TeamMail = $scope._coaches[type].UserEmail;
                                $scope._seasonTeam.TeamPhone = $scope._coaches[type].PhoneNumber;
                            }
    
                            displayCoach(type);
                            $('#' + type + 'Modal').modal('hide');
                        });
                    }
                    else if (type === 'AC0' || type === 'AC1') {
                        coachObj = {
                            SeasonTeamId: _seasonTeamId,
                            TeamCoachId: 0,
                            CoachId: coach.CoachId,
                            CoachTitle: 'AC'
                        }
                        notifyCoachList.push(coach);
                        API.post('/organization/saveseasonteamcoach', JSON.stringify(coachObj)).then(function (data) {
    
                            if (type.substr(type.length - 1) === '1' && $scope._coaches.AC[0] === undefined) {
                                $scope._coaches.AC.push(coach);
                                $scope._coaches.AC.push(coach);
                            }
                            else {
                                $scope._coaches.AC[type.substr(type.length - 1)] = coach;
                            }
    
                            $scope._coaches.AC[type.substr(type.length - 1)].TeamCoachId = data.ReturnPrimaryID;
                            displayCoach(type);
                            $('#' + type + 'Modal').modal('hide');
                        });
                    }
                }
            };
    
            $scope._deleteCoach = function (type) {
                if (confirm('Do you want to delete?')) {
                    var deleteURL = '/organization/DeleteSeasonTeamCoach/';
                    var tempCoachId = '';
    
                    if (type === 'HC' || type === 'RC' || type === 'TM') {
                        deleteURL += $scope._coaches[type].TeamCoachId;
                        tempCoachId = $scope._coaches[type].TeamCoachId;
                    }
                    else if (type === 'AC0' || type === 'AC1') {
                        deleteURL += $scope._coaches.AC[type.substr(type.length - 1)].TeamCoachId;
                        tempCoachId = $scope._coaches.AC[type.substr(type.length - 1)].TeamCoachId;
                    }
    
                    API.delete(deleteURL).then(function (data) {
    
                        try {
                            var idx = global.getMatchedIndexByObject(notifyCoachList, 'TeamCoachId', tempCoachId)
                            notifyCoachList.splice(idx, 1);
                        } catch (e) {
                            console.log(e);
                        }
    
                        if (type === 'HC') {
                            $scope._seasonTeam.TeamMail = '';
                            $scope._seasonTeam.TeamPhone = '';
                        }
                        setEmptyCoachTemplate(type);
                    });
                }
            };
    
            */

            $scope.seasonTeamRoles = [];
            var getSeasonteamRoleList = function (isInit) {
                API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=SEASONTEAMROLE').then(function (data) {
                    if (data) {
                        $scope.seasonTeamRoles = data.SEASONTEAMROLE;
                    }
                });
            };

            var initTeamCoach = function () {
                $scope._coach = {
                    CoachId: "",
                    CoachType: ""
                };
            }
            initTeamCoach();

            $scope._getCoachList = function (type) {
                $scope._orgCoaches = [];
                initTeamCoach();
                if (_orgId && _orgId !== '0') {
                    API.get('/Organization/GetOrgCoaches/' + _orgId + '/' + _seasonTeamId + '/0/1/1').then(function (data) {
                        $scope._orgCoaches = data["OrganizationCoaches"];
                        getSeasonteamRoleList();
                        global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
                    });
                }
            };

            $scope._saveCoach = function (coach) {

                if (coach !== null) {
                    var coachObj = {
                        SeasonTeamId: _seasonTeamId,
                        TeamCoachId: 0,
                        CoachId: coach.CoachId,
                        CoachTitle: coach.CoachType
                    }

                    API.post('/organization/saveseasonteamcoach', JSON.stringify(coachObj)).then(function (data) {
                        getSeasonTeam();
                        global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
                    });
                }
            };

            $scope._deleteCoach = function (coach) {
                if (confirm('Do you want to delete?')) {
                    API.delete('/organization/DeleteSeasonTeamCoach/' + coach.TeamCoachId).then(function (data) {
                        getSeasonTeam();
                    });
                }
            };


            /*************************** Team Roster Section ********************************/

            $scope.orderByDataSourceForAvailablePlayers = {
                transport: {
                    read: function (e) {
                        e.success($scope._orderBy["listForAvailablePlayers"]);
                    }
                }
            };

            $scope.orderByDataSourceForRoster = {
                transport: {
                    read: function (e) {
                        e.success($scope._orderBy["listForRoster"]);
                    }
                }
            };

            function isDuplicateInLineup(playerId) {
                //   alert(playerId);
                var isDuplicate = false;
                var count = 0;
                for (var i = 1; i <= lineupCount; i++) {
                    if ($scope._lineupCard['SL' + i].length > 0 && $scope._lineupCard['SL' + i][0].PlayerId == playerId) {
                        count++;
                        if (count > 1) {
                            break;
                        }
                    }
                }
                if (count > 1) {
                    return true;
                }
                else {
                    return false;
                }
            };

            //Changes
            function setPositionProperties(evt, toPosition) {
                try {
                    var positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', toPosition, null);
                    $scope._rp[toPosition][evt.newIndex]['PositionId'] = positionLookup['PositionId'];
                    $scope._rp[toPosition][evt.newIndex]['PositionNumber'] = positionLookup['PositionNumber'];
                    $scope._rp[toPosition][evt.newIndex]['PositionName'] = positionLookup['PositionName'];
                    $scope._rp[toPosition][evt.newIndex]['ShortName'] = positionLookup['ShortName'];
                } catch (e) {
                    console.log(e);
                }
            }

            function deleteFromLineUp(playerId, pos) {
                for (var i = 1; i <= lineupCount; i++) {
                    if ($scope._lineupCard['SL' + i].length > 0) {
                        if ($scope._lineupCard['SL' + i][0].PlayerId == playerId && $scope._lineupCard['SL' + i][0].ShortName == pos) {
                            $scope._lineupCard['SL' + i] = [];
                            $scope.$apply();
                            break;
                        }
                    }
                }
            };

            function removeFromLineUpByPlayerId(playerId) {
                for (var i = 1; i <= lineupCount; i++) {
                    if ($scope._lineupCard['SL' + i].length > 0 && $scope._lineupCard['SL' + i][0].PlayerId == playerId) {
                        $scope._lineupCard['SL' + i] = [];
                        $scope.$apply();
                        break;
                    }
                }
            };

            //Checks if a player is present in any of the position
            function isPresentInRosterPosition(playerId) {
                var bool = false;
                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 0; j < $scope._rp[tempPositions[i]].length; j++) {
                        if ($scope._rp[tempPositions[i]][j].PlayerId == playerId) {
                            bool = true;
                            break;
                        }
                    }
                }
                return bool;
            };

            function removeFromRoster(playerId, evt) {
                for (var i = 0; i < $scope._roster.length; i++) {
                    if ($scope._roster[i].PlayerId == playerId) {
                        $scope._roster.splice(i, 1);
                        break;
                    }
                }
                $scope.$apply();
                $("#player-" + playerId).css("background-color", "#FFF");
            };

            function removeFromAllRosterPositions(playerId) {
                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 0; j < $scope._rp[tempPositions[i]].length; j++) {
                        if ($scope._rp[tempPositions[i]][j].PlayerId == playerId) {
                            $scope._rp[tempPositions[i]].splice(j, 1);
                            break;
                        }
                    }
                }
                $scope.$apply();
            };

            function playerRemoveSelf(pos, priority) {
                //$scope._rosterPosition[pos].splice(index, 1);
                //$scope.$apply();
                $scope._rp[pos][pos + priority] = [];
                $scope.$apply();
            };

            function isDuplicateInRoster(playerId) {
                if (global.getMatchedPropertyByProperty($scope._roster, 'PlayerId', playerId, null) === null) {
                    return false;
                }
                else {
                    return true;
                }
            };

            function removeLeftBorderInRosterPostion(p) {
                var tempPositionShortName = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'PositionId', p.PositionId, 'ShortName');
                $("#rp-" + tempPositionShortName + "-" + p.PlayerId).css("border-left", "none");
            };

            function handleFilterPlayer(evt, pos) {
                try {
                    //console.log('handleFilterPlayer');
                    var playerId = parseInt($(evt.item).attr('playerid'));
                    $('.tooltip').remove();

                    $scope._rp[pos].splice(evt.oldIndex, 1);
                    $scope.$apply();

                    if (!isPresentInRosterPosition(playerId)) {
                        removeFromRoster(playerId, evt);
                    }

                    deleteFromLineUp(playerId, pos);

                } catch (e) {
                    console.log('Error removing player from roster.');
                    console.log(e);
                }
            };

            function handleFilterLineupCard(evt, config) {
                //console.log('handleFilterLineupCard');
                evt.item.parentNode.removeChild(evt.item);
                $('.tooltip').remove();
                $scope._lineupCard[config['Position']].splice(evt.oldIndex, 1);
                $scope.$apply();
                removeLeftBorderInRosterPostion(config['Player']);
            };

            function maxPlayerInLineupRule(pos, lineupNum) {
                var count = 0;
                var positionName = (pos == 'DF') ? 'Defenders' : (pos == 'MF') ? 'MidFielders' : (pos == 'FW') ? 'Forwards' : pos;
                for (var i = 1; i <= lineupCount; i++) {
                    if ($scope._lineupCard['SL' + i].length > 0) {
                        if ($scope._lineupCard['SL' + i][0].ShortName == pos) {
                            count++;
                        }
                    }
                }

                if (pos == 'GK' && count > 1) {
                    $scope._lineupCard['SL' + lineupNum] = [];
                    $scope.$apply();
                    alert('You cannot have more than 1 Goal Keeper in lineup card.');
                    return true;
                }
                else if ((pos == 'DF' || pos == 'MF' || pos == 'FW') && count > 5) {
                    $scope._lineupCard['SL' + lineupNum] = [];
                    $scope.$apply();
                    alert('You cannot have more than 5 ' + positionName + ' in lineup card.');
                    return true;
                }
                else {
                    return false;
                }
            };

            //Changes
            function handleAddPlayer(player, evt, pos) {
                //console.log('handleAddPlayerSoccer');

                var isDoopleGanger = checkDuplicate(pos, player.PlayerId);

                if (isDoopleGanger) {
                    $scope._rp[pos].splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Cannot add duplicate player.');
                }
                else if (!isDuplicateInRoster(player.PlayerId)) {
                    $scope._roster.push(player);
                    $(evt.item).css("background-color", "#F2F2F2");
                    $scope.$apply();
                }
                setPositionProperties(evt, pos);

            };

            function handleAddLineUpCard(evt, config) {
                var isDuplicate = isDuplicateInLineup(config['Player']['PlayerId']);

                if (isDuplicate) {
                    $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Cannot add duplicate player in the Line up card.');
                }
                else if (maxPlayerInLineupRule(config['FromPosition'], config.LineupNumber)) {
                    console.log('Max rule for each position reached.');
                }
                else {
                    $(evt.item).css("border-left", "3px solid #FF8C21");
                }
            }

            //Changes
            function checkDuplicate(pos, playerId) {
                var doopleGangerCount = 0;
                var hasDoopleGanger = false;
                for (var i = 0; i < $scope._rp[pos].length; i++) {
                    if ($scope._rp[pos][i].PlayerId === playerId) {
                        doopleGangerCount += 1;
                        if (doopleGangerCount > 1) {
                            hasDoopleGanger = true;
                            break;
                        }
                    }
                }
                return hasDoopleGanger;
            };

            function configureSortableList() {

                //Available players list configurations
                $scope._availablePlayerConfig = {
                    group: { name: 'available', pull: 'clone', put: false },
                    animation: 150,
                    sort: false
                };

                //RosterList configurations
                $scope._rosterConfig = {
                    group: { name: 'roster', pull: false, put: false },
                    animation: 150,
                    sort: false,
                    filter: '.js-remove',
                    onFilter: function (evt) {
                        try {
                            evt.item.parentNode.removeChild(evt.item);
                            $('.tooltip').remove();
                            var playerId = parseInt($(evt.item).attr('playerid'));
                            removeFromRoster(playerId, evt);
                            removeFromAllRosterPositions(playerId);
                            removeFromLineUpByPlayerId(playerId);
                        } catch (e) {
                            console.log('Error removing player from roster.');
                        }
                    }
                };

                //Roster position configurations
                $scope._rosterPositionConfig = function (pos) {
                    var configuration =
                    {
                        group: { name: 'pos', pull: 'clone', put: ['pos', 'available'] },
                        animation: 150,
                        filter: '.js-remove',
                        onFilter: function (evt) {
                            handleFilterPlayer(evt, pos);
                        },
                        onAdd: function (player, evt) {
                            handleAddPlayer(player, evt, pos);
                        },
                        sort: true,
                        onRemove: function (evt) {
                            //handleRemovePlayer(evt, pos);
                        },
                        onStart: function (e) {
                            $('.tooltip').hide();
                        }
                    }
                    return configuration;
                };

                //lineup configurations
                $scope._lineupConfig = function (lineupNumber) {

                    var configuration =
                    {
                        group: { name: 'startingLineup', pull: true, put: ['pos', 'startingLineup'] },
                        animation: 150,
                        sort: false,
                        filter: '.js-remove',
                        onFilter: function (evt, item) {
                            var config = {
                                Position: 'SL' + $(evt.from).attr('position'),
                                Player: item
                            }
                            handleFilterLineupCard(evt, config);
                        },
                        onAdd: function (item, evt) {
                            //console.log('onAddLineup');
                            var config = {
                                Player: item,
                                Position: 'SL' + lineupNumber,
                                LineupNumber: lineupNumber,
                                FromPosition: $(evt.from).attr('position')
                            }
                            handleAddLineUpCard(evt, config);
                        }
                    };
                    return configuration;
                }
            }

            // Default configs
            configureSortableList();

            // Same as TeamRosterApproval page for disapprove
            var _saveRosterStatus = function (status) {

                // Revert back to saved state from approved state
                if (isOrgAdmin === true) {
                    status = 'S';
                    var saveObj = {
                        SeasonTeamId: _seasonTeamId,
                        RosterStatus: status,
                        Notes: "",
                        Notify: false
                    };

                    API.post('/organization/TeamRosterApprovalUpdate', JSON.stringify(saveObj)).then(function (data) {
                        $scope.rosterSubmitButtonText = 'Approve';
                        $scope._seasonTeam.RosterStatus = 'saved';
                        //getSeasonTeam();
                    });
                }
            }

            //Save Roster section (roster position, lineups)
            $scope._saveRoster = function (type) {
                //console.log(JSON.stringify($scope._rp));

                if (type !== 'SAVE' && type !== 'SUBMIT') {
                    return;
                }

                //Condition for revert "approve" state to "save"
                //if (type === 'SUBMIT' && isOrgAdmin && $scope._seasonTeam.RosterStatus === 'approved') {
                //if (confirm("Are you sure you want to allow roster change ?")) { _saveRosterStatus('S'); }
                //return;
                //}

                var saveObj = {
                    SeasonTeamId: _seasonTeamId,
                    RosterStatusType: type,
                    RosterPositions: [],
                    LineUpCards: [
                        { PlayerId: 29414, PositionId: 52, PriorityId: 0 },
                    ]
                };

                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 0; j < $scope._rp[tempPositions[i]].length; j++) {
                        saveObj.RosterPositions.push(
                            {
                                PlayerId: $scope._rp[tempPositions[i]][j].PlayerId,
                                PositionId: global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', tempPositions[i], 'PositionId'),
                                PriorityId: j
                            }
                        );
                    }
                }

                for (var i = 1; i <= lineupCount; i++) {
                    angular.forEach($scope._lineupCard['SL' + i], function (obj, key) {
                        saveObj.LineUpCards.push(
                            {
                                PlayerId: obj.PlayerId,
                                LineUpNumber: i,
                                IsDesignatedHitter: false,
                                DesignatedHitterId: 0,
                                IsSubstitute: false,
                                PositionId: (obj.PositionId !== undefined) ? obj.PositionId : 1
                            }
                        );
                    });
                }

                var rosterSize = $scope._roster.length;
                var maxSize = $scope._seasonTeam.MaxRosterSize;
                var minSize = $scope._seasonTeam.MinRosterSize;

                var callSaveRosterApi = function () {
                    //console.log('saveRoster');
                    //console.log(saveObj);
                    API.post('/organization/SaveSeasonTeamRoster', JSON.stringify(saveObj)).then(function (data) {
                        getSeasonTeam();
                    });
                };

                var checkNotifyCase = function () {
                    if (isOrgAdmin && type === 'SUBMIT' && notifyCoachList.length > 0) {
                        dialogService.showDialog('Notification confirmation', 'Do you want to notify the assigned coaches about this team roster?')
                            .then(function () {
                                saveObj.Notify = true;
                                callSaveRosterApi();
                            }, function () {
                                saveObj.Notify = false;
                                callSaveRosterApi();
                            });
                    }
                    else {
                        callSaveRosterApi();
                    }
                };

                if (rosterSize >= minSize && rosterSize <= maxSize) {
                    checkNotifyCase();
                }
                else {
                    if (confirm("Roster size does not lie between " + minSize + "(min size) & " + maxSize + "(max size). Are you sure you want to save?")) {
                        checkNotifyCase();
                    }
                }

            };

            // Tooltip templates
            $scope._tooltip = function (player) {

                if (!player['PlayerPosition'] || player['PlayerPosition'].length === 0) {
                    player['PlayerPosition'] = 'N/A';
                }

                var defaultDominantType = 'R';
                var dominantHtml = '';
                if (player['DominantJSON'] && player['DominantJSON'].length > 0) {
                    angular.forEach(player['DominantJSON'], function (obj, key) {
                        if (!obj['DominantType']) {
                            obj['DominantType'] = defaultDominantType;
                        }
                        dominantHtml += '<span class="tip-span">' + obj['DominantPlaceName'] + ': ' + obj['DominantType'] + '</span>';
                    });
                }
                if (!player['GraduationYear'] || player['GraduationYear'].length === 0) {
                    player['GraduationYear'] = 'N/A';
                }
                if (!player['PlayerAge']) {
                    player['PlayerAge'] = 'N/A';
                }
                var dob = '';
                if (player['Dob']) {
                    dob = ' (' + player['Dob'] + ')';
                }
                else {
                    player['Dob'] = '';
                }

                var img = player["UserProfileImage"] ? player["UserProfileImage"] : (baseURL + '/Content/assets/images/ppn/user.jpg');

                var template = '<div class="tooltip-wrap clearfix"><div class="pull-left toltip-tauko"><img class="img-thumbnail" src="' + img +
                    '" alt="" /></div><div class="pull-left toltip-jiu"><span class="tip-span"><b>' + player['UserFullName'] +
                    '</b></span><span class="tip-span">Positions: ' + player['PlayerPosition'] + '</span>' + dominantHtml +
                    '<span class="tip-span">Graduation: ' + player['GraduationYear'] + '</span><span class="tip-span"> Age: ' +
                    player['PlayerAge'] + ' yrs' + dob + '</span></div></div>';

                return {
                    title: template,
                    checked: true
                };
            };

            $scope._tooltipA = function (player) {
                //console.log(player);
                if (!player['PlayerPosition']) {
                    player['PlayerPosition'] = 'N/A';
                }

                var defaultDominantType = 'R';
                var dominantHtml = '';
                if (player['DominantJSON'] && player['DominantJSON'].length > 0) {
                    angular.forEach(player['DominantJSON'], function (obj, key) {
                        if (!obj['DominantType']) {
                            obj['DominantType'] = defaultDominantType;
                        }
                        dominantHtml += '<br>' + obj['DominantPlaceName'] + ': ' + obj['DominantType'];
                    });
                }

                if (!player['GraduationYear']) {
                    player['GraduationYear'] = 'N/A';
                }
                if (!player['PlayerAge']) {
                    player['PlayerAge'] = 'N/A';
                }
                var dob = '';
                if (player['Dob']) {
                    dob = ' (' + player['Dob'] + ')';
                }
                else {
                    player['Dob'] = '';
                }

                return {
                    title: 'Positions: ' + player['PlayerPosition'] + dominantHtml +
                        '<br/>Graduation: ' + player['GraduationYear'] + '<br/>Age: ' + player['PlayerAge'] + ' yrs' + dob,
                    checked: true
                };
            };

            $scope._tooltipR = function (player) {
                //console.log(player);
                if (!player['PlayerPosition']) {
                    player['PlayerPosition'] = 'N/A';
                }

                var defaultDominantType = 'R';
                var dominantHtml = '';
                if (player['DominantJSON'] && player['DominantJSON'].length > 0) {
                    angular.forEach(player['DominantJSON'], function (obj, key) {
                        if (!obj['DominantType']) {
                            obj['DominantType'] = defaultDominantType;
                        }
                        dominantHtml += '<br>' + obj['DominantPlaceName'] + ': ' + obj['DominantType'];
                    });
                }

                if (!player['GraduationYear']) {
                    player['GraduationYear'] = 'N/A';
                }
                if (!player['PlayerAge']) {
                    player['PlayerAge'] = 'N/A';
                }
                var dob = '';
                if (player['Dob']) {
                    dob = ' (' + player['Dob'] + ')';
                }
                else {
                    player['Dob'] = '';
                }

                return {
                    title: 'Positions: ' + player['PlayerPosition'] + dominantHtml + '<br/>Graduation: ' + player['GraduationYear'] +
                        '<br/>Age: ' + player['PlayerAge'] + ' yrs' + dob,
                    checked: true
                };
            };

            $scope.tooltipContentA = function (player) {
                return $scope._tooltipA(player).title;
            }

            $scope.tooltipContent = function (player) {
                return $scope._tooltip(player).title;
            }

            $scope._rosterStatusHistoryList = [];
            $scope.rosterStatusHistory = function () {
                if ($scope._seasonTeam.RosterStatus == 'approved' || $scope._seasonTeam.RosterStatus == 'rejected') {
                    API.get('/organization/GetRosterApprovalNotes/' + _seasonTeamId).then(function (data) {
                        //alert(JSON.stringify(data));
                        $scope._rosterStatusHistoryList = [];
                        $scope._rosterStatusHistoryList = data;
                        $('#RosterStatusHistoryModal').modal('show');
                    });
                }
            }

            $scope.printTeamRosterGeneral = function () {
                window.open(baseURL + '/admin-c#/teamrostergeneralprint?seasonTeamId=' + _seasonTeamId, '_blank');
            }

            $scope.goToRegisterPage = function (item) {
                var url = baseURL + '/account/#/register' + '?teamcode=' + item.TeamCode + '&type=' + 'pl';
                $scope._joinPlayerUrl = url;
                global.slideModalShow('#TeamRosterRegisterUrlCopySlider', '.page-header', 'M');
            };
            $scope.TeamRosterRegisterUrlCopySliderCloseBtn = function () {
                global.slideModalShow('#TeamRosterRegisterUrlCopySlider', '.page-header', 'S');
                $('#TeamRosterRegisterUrlCopySlider.popupSlide').attr('size', '');
            };
            $scope.TeamRosterRegisterUrlCopySliderCompExp = function () {
                global.slideModalMinMax('#TeamRosterRegisterUrlCopySlider', '.page-header', 'S');
            };

            //for slider
            $scope.teamRosterEditCompExp = function () {
                global.slideModalMinMax('#teamRosterEdit', '.page-header');
            };

            // window resize handler
            global.sliderResize();

        }]);

})(angular.module('AdminCoachModuleSPA'));