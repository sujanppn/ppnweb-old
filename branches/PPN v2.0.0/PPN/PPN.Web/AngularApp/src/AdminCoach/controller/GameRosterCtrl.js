
(function (module) {

    //Baseball
    module.controller('GameRosterCtrl', ['$scope', 'API', '$compile', 'dialogService', '$location',
    function ($scope, API, $compile, dialogService, $location) {

        var isMobNTab = window.global.isTabOrMobile;

        if (isMobNTab) {
            $scope.isMobNTab = true;
        }
        else {
            $scope.isMobNTab = false;
        }

        var path = $location.search();
        //console.log("location: " + JSON.stringify($location));
       // alert("path: "+ JSON.stringify(path));
        var eventMetaID = path.eid;
        var _seasonTeamId = path.sid;
        var returnUrl = path.ReturnUrl;

        var _orgId = 0;

        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }
        else {
            location.assign(baseURL + '/admin-c#/organization?orgid=0');
        }

        var _sportsID = 0;
        $scope._sportsName = "";
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = localStorage._OrgSportsId;
            $scope._sportsName = localStorage._OrgSportsName;
        }

        var printCount = 0;
        var isPrintPage = false;
        if (window.location.href.indexOf('gameRosterPrint') > -1) {
            isPrintPage = true;
        }

        /************************* Season Team Section *****************************/

        var dummyTeamLogoURL = baseURL + '/Content/images/dummy-profile-img.png';
        $scope.dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
        $scope.editMode_SeasonTeam = false;
        $scope._rosterPositionList = [];
        $scope._rosterLookup = {};
        $scope._lineupCard = {};
        $scope._substituteCard = [];
        $scope._gameEvent = null;
        $scope._printLineupCard = [];
        $scope._printSubstituteCard = [];

        $scope._coachListForPrint = [];

        $scope._roster = [];
        $scope._orderBy = {
            forAvailablePlayers: 'UserFullName',
            forRoster: 'UserFullName',
            listForAvailablePlayers: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'LastPosition', Label: 'Position' }, { Value: 'LastSeasonTeamName', Label: 'Team' }],
            listForRoster: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'PlayerPosition', Label: 'Position' }, { Value: 'SeasonTeam', Label: 'Team' }]
        };
        //position-wise players in roster
        $scope._rosterPosition = {
            LF: [], CF: [], RF: [], SS: [], B1: [], B2: [], B3: [], EH: [], C: [], DH: [], SP: [], RP: [], SRP: []
        };
        // Unique PlayerIds loaded initially in roster positions
        var tempPositions = ['LF', 'CF', 'RF', 'SS', 'B1', 'B2', 'B3', 'EH', 'C', 'DH', 'SP', 'RP', 'SRP'];
        //["isTrusted", "item", "from", "clone", "oldIndex", "newIndex"]
        var primaryRuleExceptions = ['EH', 'SP', 'RP', 'SRP'];
        var tempPositionAfterExceptions = global.getArrayNotInArray(tempPositions, primaryRuleExceptions);

        var lineupCount = 13;
        var substituteCount = 4;
        $scope.rosterSubmitButtonText = 'Submit';
        try {
            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
            var currentOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null);
            if (currentOrg['RoleName'] === 'Org_Admin' || currentOrg['RoleName'] === 'Org_Executive') {
                $scope.rosterSubmitButtonText = 'Approve';
            }
        } catch (e) {
            console.log('Error regarding user roles.');
        }

        //Pre-defined roster position holders
        $scope._rp = {
            LF: { LF1: [], LF2: [], LF3: [], LF4: [] },
            CF: { CF1: [], CF2: [], CF3: [], CF4: [] },
            RF: { RF1: [], RF2: [], RF3: [], RF4: [] },
            SS: { SS1: [], SS2: [], SS3: [], SS4: [] },
            B1: { B11: [], B12: [], B13: [], B14: [] },
            B2: { B21: [], B22: [], B23: [], B24: [] },
            B3: { B31: [], B32: [], B33: [], B34: [] },
            EH: { EH1: [], EH2: [], EH3: [], EH4: [] },
            C: { C1: [], C2: [], C3: [], C4: [] },
            DH: { DH1: [], DH2: [], DH3: [], DH4: [] },
            SP: { SP1: [], SP2: [], SP3: [], SP4: [], SP5: [] },
            RP: { RP1: [], RP2: [], RP3: [], RP4: [] },
            SRP: { SRP1: [], SRP2: [], SRP3: [], SRP4: [] }
        };

        $scope.toggleEditSeasonTeam = function () {
            $scope.editMode_SeasonTeam = (!$scope.editMode_SeasonTeam);
        };

        function ifExistsInLineupcardList() {

        }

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

        //Get all data for this game event of season team
        var getGameRosterDetails = function () {
            API.get('/organization/GetGameRosterDetails/' + eventMetaID, { ShowLoader: true }).then(function (data) {
                //console.log('GetGameRosterDetails');
                //console.log(data);

                $scope._rosterPosition = {
                    LF: [], CF: [], RF: [], SS: [], B1: [], B2: [], B3: [], EH: [], C: [], DH: [], SP: [], RP: [], SRP: []
                };

                $scope._rp = {
                    LF: { LF1: [], LF2: [], LF3: [], LF4: [] },
                    CF: { CF1: [], CF2: [], CF3: [], CF4: [] },
                    RF: { RF1: [], RF2: [], RF3: [], RF4: [] },
                    SS: { SS1: [], SS2: [], SS3: [], SS4: [] },
                    B1: { B11: [], B12: [], B13: [], B14: [] },
                    B2: { B21: [], B22: [], B23: [], B24: [] },
                    B3: { B31: [], B32: [], B33: [], B34: [] },
                    EH: { EH1: [], EH2: [], EH3: [], EH4: [] },
                    C: { C1: [], C2: [], C3: [], C4: [] },
                    DH: { DH1: [], DH2: [], DH3: [], DH4: [] },
                    SP: { SP1: [], SP2: [], SP3: [], SP4: [] },
                    RP: { RP1: [], RP2: [], RP3: [], RP4: [] },
                    SRP: { SRP1: [], SRP2: [], SRP3: [], SRP4: [] }
                };

                initializeLineupCards();

                //$scope._seasonTeam = data.OrgSeasonTeam;

                $scope._availablePlayers = data.OrgPlayerConfigList;
                
                $scope._coachListForPrint = data["OrgCoachConfigList"];

                $scope._teamCoaches = data["OrgCoachConfigList"];
                
                if (data["OrgGameEvent"].RosterPhoto != null && data["OrgGameEvent"].RosterPhoto != '') {
                    $scope.teamLogo = data["OrgGameEvent"].RosterPhoto + '?v=' + Date.now();
                }
                else {
                    $scope.teamLogo = dummyTeamLogoURL;
                }

                if (data["OrgGameEvent"]["GameRosterStatus"]) {
                    data["OrgGameEvent"].GameRosterStatus = data["OrgGameEvent"].GameRosterStatus.toLowerCase();
                }

                if (path.teamType == "away") {
                    var tempSeasonTeamName = data["OrgGameEvent"].SeasonTeamName;
                    var tempOpponentTeamName = data["OrgGameEvent"].OpponentTeamName;

                    data["OrgGameEvent"].SeasonTeamName = tempOpponentTeamName;
                    data["OrgGameEvent"].OpponentTeamName = tempSeasonTeamName;
                }

                $scope._gameEvent = data["OrgGameEvent"];

                // Position ShortName if 1B,2B or 3B then change to B1,B2 and B3 for forming a valid array names
                angular.forEach(data["OrgSportWisePositionList"], function (obj, key) {
                    if ($.inArray(obj.ShortName, ['1B', '2B', '3B']) !== -1) {
                        data["OrgSportWisePositionList"][key]['ShortName'] = 'B' + obj.ShortName.substr(0, 1);
                    }
                });

                $scope._rosterPositionList = data["OrgSportWisePositionList"];
                $scope._roster = data["OrgGameRosterPlayerList"];

                angular.forEach(data["OrgRosterPositionList"], function (obj, key) {
                    if ($.inArray(obj.ShortName, ['1B', '2B', '3B']) !== -1) {
                        obj.ShortName = 'B' + obj.ShortName.substr(0, 1);
                    }
                    if ($.inArray(obj.ShortName, tempPositions) !== -1) {
                        var pos = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', obj['ShortName'], null);
                        obj['PositionNumber'] = pos['PositionNumber'];
                        $scope._rosterPosition[obj.ShortName].push(obj);
                        ////_oldPlayerIds[obj.ShortName].push(obj.PlayerId);

                        //Changes
                        $scope._rp[obj.ShortName][obj.ShortName + (obj.PositionPriority + 1).toString()].push(obj);
                    }

                });

                setTimeout(function () {
                    angular.forEach($scope._roster, function (obj, key) {
                        $('#player-' + obj.PlayerId).css("background-color", "#F2F2F2");
                    });
                }, 2000);

                angular.forEach(data['LineUpCardList'], function (obj, key) {
                    if (obj.IsSubstitute) {
                        $scope._substituteCard.push(obj);
                        $scope._printSubstituteCard.push(obj);
                    }
                    else {
                        $scope._lineupCard['hitter' + obj['LineUpNumber']].push(obj);
                        $scope._printLineupCard.push(obj);
                    }
                    setTimeout(function () {
                        $("#rp-" + obj.PositionNumber + "-" + obj.PlayerId).css("border-left", "3px solid #FF8C21");
                    }, 1000);
                });

                if (isPrintPage) {
                    printCount++;
                    if (printCount < 2) {
                        setTimeout(function () {
                            window.print();
                        }, 3000);
                    }
                }
            });
        };

        var loadLookUpList = function (isInit) {
            API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=PLAYINGCATEGORY,ORGSPONSER').then(function (data) {
                //console.log('rosterLookup');
                //console.log(data);
                $scope._rosterLookup = data;
                if (isInit) {
                    getGameRosterDetails();
                }
            });
        };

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
            var template = '<div ng-click="_getCoachList(' + "'" + type + "'" + ')"><div class="rost-img-wrapper"><img src="/Content/assets/images/adduser.png"> </div></div>';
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
                    API.get('/Organization/GetGameRosterCoachList/' + _orgId + '/' + eventMetaID).then(function (data) {
                        $scope._orgCoaches = data['CoachInfo'];
                        global.slideModalShow('#' + type + 'Model', '.page-header', 'S');
                    });
                }
            }
        };

        $scope._saveCoach = function (coach, type) {

            if (coach !== null) {
                var coachObj = {
                    GameRosterId: 0,
                    GameRosterCoachId: 0,
                    CoachId: 0,
                    CoachTitle: ''
                }

                if (type === 'HC' || type === 'RC' || type === 'TM') {

                    coachObj = {
                        GameRosterId: eventMetaID,
                        GameRosterCoachId: 0,
                        CoachId: coach.CoachId,
                        CoachTitle: type
                    }

                    API.post('/organization/SaveGameRosterCoach', JSON.stringify(coachObj)).then(function (data) {

                        angular.copy(coach, $scope._coaches[type]);
                        $scope._coaches[type].GameRosterCoachId = data.ReturnPrimaryID;

                        displayCoach(type);
                        //$('#' + type + 'Modal').modal('hide');

                        global.slideModalShow('#' + type + 'Model', '.page-header');
                        // $('#setAviableStatusSlider.popupSlide').attr('size', '');
                        $('#' + type + 'Model.popupSlide').attr('size', '');
                    });
                }
                else if (type === 'AC0' || type === 'AC1') {
                    coachObj = {
                        GameRosterId: eventMetaID,
                        GameRosterCoachId: 0,
                        CoachId: coach.CoachId,
                        CoachTitle: 'AC'
                    }

                    API.post('/organization/SaveGameRosterCoach', JSON.stringify(coachObj)).then(function (data) {

                        if (type.substr(type.length - 1) === '1' && $scope._coaches.AC[0] === undefined) {
                            $scope._coaches.AC.push(coach);
                            $scope._coaches.AC.push(coach);
                        }
                        else {
                            $scope._coaches.AC[type.substr(type.length - 1)] = coach;
                        }

                        $scope._coaches.AC[type.substr(type.length - 1)].GameRosterCoachId = data.ReturnPrimaryID;
                        displayCoach(type);
                        // $('#' + type + 'Modal').modal('hide');

                        global.slideModalShow('#' + type + 'Model', '.page-header');
                        // $('#setAviableStatusSlider.popupSlide').attr('size', '');
                        $('#' + type + 'Model.popupSlide').attr('size', '');
                    });
                }
            }
        };

        $scope._deleteCoach = function (type) {
            //return;
            if (confirm('Do you want to delete?')) {
                var deleteURL = '/organization/DeleteGameRosterCoach/';

                if (type === 'HC' || type === 'RC' || type === 'TM') {
                    deleteURL += $scope._coaches[type].GameRosterCoachId;
                }
                else if (type === 'AC0' || type === 'AC1') {
                    deleteURL += $scope._coaches.AC[type.substr(type.length - 1)].GameRosterCoachId;
                }

                API.delete(deleteURL).then(function (data) {
                    setEmptyCoachTemplate(type);
                });
            }
        };

        */

        // new changes - coach section
        $scope.seasonTeamRoles = [];
        var getSeasonTeamRoleList = function (isInit) {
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
                API.get('/Organization/GetGameRosterCoachList/' + _orgId + '/' + eventMetaID).then(function (data) {
                    $scope._orgCoaches = data["CoachInfo"];
                    getSeasonTeamRoleList();
                    global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
                });
            }
        };

        $scope._saveCoach = function (coach) {

            if (coach !== null) {
                var coachObj = {
                    GameRosterId: eventMetaID,
                    GameRosterCoachId: 0,
                    CoachId: coach.CoachId,
                    CoachTitle: coach.CoachType
                }

                API.post('/organization/SaveGameRosterCoach', JSON.stringify(coachObj)).then(function (data) {
                    getGameRosterDetails();
                    global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
                });
            }
        };

        $scope._deleteCoach = function (coach) {
            if (confirm('Do you want to delete?')) {
                API.delete('/organization/DeleteGameRosterCoach/' + coach.GameRosterCoachId).then(function (data) {
                    getGameRosterDetails();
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

        function initializeLineupCards() {
            $scope._lineupCard = {
                hitter1: [],
                hitter2: [],
                hitter3: [],
                hitter4: [],
                hitter5: [],
                hitter6: [],
                hitter7: [],
                hitter8: [],
                hitter9: [],
                hitter10: [],
                hitter11: [],
                hitter12: [],
                hitter13: []
            };
            $scope._substituteCard = [];
        }

        function isDuplicateInLineup(playerId) {
            var count = 0;
            for (var i = 0; i < lineupCount; i++) {
                for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                    if ($scope._lineupCard['hitter' + (i + 1)][j].PlayerId == playerId) {
                        count++;
                        if (count > 1) {
                            break;
                        }
                    }
                }
            }
            if (count < 2) {
                //for (var i = 0; i < substituteCount; i++) {
                //    for (var j = 0; j < $scope._substituteCard['substitute' + (i + 1)].length; j++) {
                //        if ($scope._substituteCard['substitute' + (i + 1)][j].PlayerId == playerId) {
                //            count++;
                //            if (count > 1) {
                //                break;
                //            }
                //        }
                //    }
                //}
                for (var i = 0; i < $scope._substituteCard.length; i++) {
                    if ($scope._substituteCard[i].PlayerId == playerId) {
                        count++;
                        if (count > 1) {
                            break;
                        }
                    }
                }
            }

            if (count > 1) {
                return true;
            }
            else {
                return false;
            }
        }

        function limitLineupSlot(config) {
            if ($scope._lineupCard[config['Position']].length === 1) {
                return false;
            }
            else if ($scope._lineupCard[config['Position']].length === 2 && $scope._lineupCard[config['Position']][0]['IsDesignatedHitter'] === true) {
                return false;
            }
            else {
                return true;
            }
        };

        function isDuplicateDesignatedHitter() {
            //console.log($scope._lineupCard);
            var count = 0;
            for (var i = 0; i < lineupCount; i++) {
                for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                    if ($scope._lineupCard['hitter' + (i + 1)][j]['IsDesignatedHitter'] === true || $scope._lineupCard['hitter' + (i + 1)][j]['ShortName'] === 'DH') {
                        count++;
                        if (count > 1) {
                            break;
                        }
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

        //function setPositionAttributes(playerId, toPosition) {
        //    try {
        //        //var player = global.getMatchedPropertyByProperty($scope._rosterPosition[toPosition], 'PlayerId', playerId, null);
        //        var playerIndex = global.getMatchedIndexByObject($scope._rosterPosition[toPosition], 'PlayerId', playerId);
        //        var positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', toPosition, null);
        //        $scope._rosterPosition[toPosition][playerIndex]['PositionId'] = positionLookup['PositionId'];
        //        $scope._rosterPosition[toPosition][playerIndex]['PositionNumber'] = positionLookup['PositionNumber'];
        //        $scope._rosterPosition[toPosition][playerIndex]['PositionName'] = positionLookup['PositionName'];
        //        $scope._rosterPosition[toPosition][playerIndex]['ShortName'] = positionLookup['ShortName'];
        //    } catch (e) {
        //        console.log(e);
        //    }
        //}

        //Changes
        function setPositionProperties(priority, toPosition) {
            try {
                var positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', toPosition, null);
                $scope._rp[toPosition][toPosition + priority][0]['PositionId'] = positionLookup['PositionId'];
                $scope._rp[toPosition][toPosition + priority][0]['PositionNumber'] = positionLookup['PositionNumber'];
                $scope._rp[toPosition][toPosition + priority][0]['PositionName'] = positionLookup['PositionName'];
                $scope._rp[toPosition][toPosition + priority][0]['ShortName'] = positionLookup['ShortName'];
            } catch (e) {
                console.log(e);
            }
        }

        function deleteFromLineUp(playerId, pos) {
            pos = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', pos, 'PositionNumber');
            var count = 0;
            for (var i = 0; i < lineupCount; i++) {
                for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                    if ($scope._lineupCard['hitter' + (i + 1)][j].PlayerId == playerId && $scope._lineupCard['hitter' + (i + 1)][j].PositionNumber == pos) {
                        count++;
                        $scope._lineupCard['hitter' + (i + 1)].splice(j, 1);
                        $scope.$apply();
                        break;
                    }
                }
            }
            if (count === 0) {
                //for (var i = 0; i < substituteCount; i++) {
                //    for (var j = 0; j < $scope._substituteCard[i].length; j++) {
                //        if ($scope._substituteCard['substitute' + (i + 1)][j].PlayerId == playerId && $scope._substituteCard['substitute' + (i + 1)][j].PositionNumber == pos) {
                //            $scope._substituteCard.splice(j, 1);
                //            $scope.$apply();
                //            break;
                //        }
                //    }
                //}
                var indexSubstitute = global.getMatchedIndexByObject($scope._substituteCard, 'PlayerId', playerId);
                $scope._substituteCard.splice(indexSubstitute, 1);
                $scope.$apply();
            }
        };

        function removeFromLineUpByPlayerId(playerId) {
            var count = 0;
            for (var i = 0; i < lineupCount; i++) {
                for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                    if ($scope._lineupCard['hitter' + (i + 1)][j].PlayerId == playerId) {
                        count++;
                        $scope._lineupCard['hitter' + (i + 1)].splice(j, 1);
                        $scope.$apply();
                        break;
                    }
                }
            }
            if (count === 0) {
                //for (var i = 0; i < substituteCount; i++) {
                //    for (var j = 0; j < $scope._substituteCard['substitute' + (i + 1)].length; j++) {
                //        if ($scope._substituteCard['substitute' + (i + 1)][j].PlayerId == playerId) {
                //            $scope._substituteCard['substitute' + (i + 1)].splice(j, 1);
                //            $scope.$apply();
                //            break;
                //        }
                //    }
                //}
                var indexSubstitute = global.getMatchedIndexByObject($scope._substituteCard, 'PlayerId', playerId);
                $scope._substituteCard.splice(indexSubstitute, 1);
                $scope.$apply();
            }
        };

        //Baseball primary position rule
        function isAlreadyPrimaryPosition(playerId, pos, evt, pullType) {
            var bool = false;
            var count = 0;

            for (var i = 0; i < tempPositionAfterExceptions.length; i++) {
                if (tempPositionAfterExceptions[i] !== pos && $scope._rosterPosition[tempPositionAfterExceptions[i]].length > 0) {
                    if ($scope._rosterPosition[tempPositionAfterExceptions[i]][0].PlayerId == playerId) {
                        count++;
                        //console.log(count);
                        if (pullType === 'copy') {
                            bool = true;
                            break;
                        }
                    }
                }
            }
            return bool;
        };

        function isPresentInRosterPosition(playerId) {
            var bool = false;
            for (var i = 0; i < tempPositions.length; i++) {
                for (var j = 1; j <= 4; j++) {
                    if ($scope._rp[tempPositions[i]][tempPositions[i] + j.toString()].length > 0 && $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()][0].PlayerId == playerId) {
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
                for (var j = 1; j <= 4; j++) {
                    if ($scope._rp[tempPositions[i]][tempPositions[i] + j.toString()].length > 0 && $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()][0].PlayerId == playerId) {
                        $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()] = [];
                        break;
                    }
                }
            }
            $scope.$apply();
        };

        function playerRemoveSelf(pos, priority) {
            $scope._rp[pos][pos + priority] = [];
            $scope.$apply();
        };

        function isPrimaryPosition(playerId, pos) {
            var bool = false;
            if ($scope._rosterPosition[pos].length > 0) {
                if ($scope._rosterPosition[pos][0].PlayerId == playerId) {
                    bool = true;
                }
            }
            return bool;
        };

        function islimitReachedInRosterPosition(pos) {
            return false;

            var limit = (pos === 'SP') ? 5 : 4;

            if ($scope._rosterPosition[pos].length < limit) {
                $scope._rosterPositionConfig[pos].group.put = ['pos', 'available'];
                return false;
            }
            else {
                $scope._rosterPositionConfig[pos].group.put = false;
                console.log('Cannot have more than ' + limit + ' players in this position.' + pos);
                return true;
            }
        }

        function isDuplicateInRoster(playerId) {
            if (global.getMatchedPropertyByProperty($scope._roster, 'PlayerId', playerId, null) === null) {
                return false;
            }
            else {
                return true;
            }
        }

        function handleMoveOrCopy(pullType, evt, playerId, toPosition, toPriority) {
            var fromPriority = $(evt.from).attr('priority');
            var fromPosition = $(evt.from).attr('position');
            if (pullType === 'move') {
                if ($.inArray(toPosition, primaryRuleExceptions) !== -1 && toPosition !== fromPosition) {
                    //Don't remove, just copy
                }
                else {
                    playerRemoveSelf(fromPosition, fromPriority);
                }
            }
            //For both move & copy
            //if (evt.newIndex === 0 || pullType === 'filter') {
            //    setPositionAttributes(playerId, toPosition);
            //}
            if (pullType !== 'filter' && toPriority == '1') {
                //setPositionAttributes(playerId, toPosition);
                setPositionProperties(toPriority, toPosition);
            }
        }

        function getPullTypeInRosterPosition(evt, priority, isSortType) {
            var itemSource = $(evt.from).attr('ng-sortable');
            var fromPriority = $(evt.from).attr('priority');

            if (itemSource.indexOf('_rosterPositionConfig') !== -1 && fromPriority === '1' && priority === '1') {
                return 'move';
            }
            else if (isSortType) {
                return 'move';
            }
            else {
                return 'copy';
            }
        };

        function removeLeftBorderInRosterPostion(positionNumber, playerId) {
            $("#rp-" + positionNumber + "-" + playerId).css("border-left", "none");
        };

        //Handle drag & drop events
        function handleSortPlayer(evt, pos) {
            //All conditions here
        }

        function handleFilterPlayer(evt, pos) {
            try {
                //console.log('handleFilterPlayer');
                var playerId = parseInt($(evt.item).attr('playerid'));

                //Changes
                var priority = $(evt.item).parent().attr('priority');
                $scope._rp[pos][pos + priority] = [];
                $scope.$apply();

                $('.tooltip').remove();

                if (!isPresentInRosterPosition(playerId)) {
                    removeFromRoster(playerId, evt);
                }

                //Remove from Lineup card
                deleteFromLineUp(playerId, pos);
                handleMoveOrCopy('filter', evt, playerId, pos, priority);
                islimitReachedInRosterPosition(pos);
            } catch (e) {
                console.log('Error removing player from roster.');
                console.log(e);
            }
        };

        //Changes
        function handleAddPlayer(player, evt, pos, priority) {

            var isPositionOccupied = ($scope._rp[pos][pos + priority].length > 1) ? true : false;
            var isDupleGanger = checkDuplicate(pos, player.PlayerId);
            var isSortType = ($(evt.from).attr('position') == pos);
            var pullType = getPullTypeInRosterPosition(evt, priority, isSortType);
            var allowDrop = primaryPositionRule(player.PlayerId, pos, pullType);

            if (isPositionOccupied) {
                $scope._rp[pos][pos + priority].splice(evt.newIndex, 1);
                $scope.$apply();
                //alert('Position is already occupied.');
            }
            else if (isDupleGanger && !isSortType) {
                $scope._rp[pos][pos + priority].splice(0, 1);
                $scope.$apply();
                alert('Cannot add duplicate player.');
            }
            else {
                if (priority === '1' && ($.inArray(pos, tempPositionAfterExceptions) !== -1)) {
                    if (allowDrop) {

                        if (!isDuplicateInRoster(player.PlayerId)) {
                            //console.log('bgcolor');
                            $scope._roster.push(player);
                            $(evt.item).css("background-color", "#F2F2F2");
                            $scope.$apply();
                        }

                        //Remove old position for move OR If From and To positions are same
                        //if (pullType === 'move' || isSortType) {
                        //    var oldPosition = $(evt.from).attr('position');
                        //    var oldPriority = $(evt.from).attr('priority');
                        //    $scope._rp[oldPosition][oldPosition + oldPriority].splice(0, 1);
                        //    $scope.$apply();
                        //}

                        //setPositionProperties(priority, pos);
                        handleMoveOrCopy(pullType, evt, player.PlayerId, pos, priority);
                    }
                    else {
                        $scope._rp[pos][pos + priority].splice(0, 1);
                        $scope.$apply();
                        alert('Player is already assigned in another primary position.');
                    }
                }
                else {
                    if (!isDuplicateInRoster(player.PlayerId)) {
                        $scope._roster.push(player);
                        $(evt.item).css("background-color", "#F2F2F2");
                        $scope.$apply();
                    }

                    //Remove old position for move OR If From and To positions are same
                    //if (pullType === 'move' || isSortType) {
                    //    var oldPosition = $(evt.from).attr('position');
                    //    var oldPriority = $(evt.from).attr('priority');
                    //    $scope._rp[oldPosition][oldPosition + oldPriority].splice(0, 1);
                    //    $scope.$apply();
                    //}

                    //setPositionProperties(priority, pos);
                    handleMoveOrCopy(pullType, evt, player.PlayerId, pos, priority);
                }
            }

        }

        function handleRemovePlayer(evt, pos) {
            islimitReachedInRosterPosition(pos);
        }

        function handleAddLineUpCard(evt, config) {
            var isDuplicate = isDuplicateInLineup(config['Player']['PlayerId']);

            //if (evt.oldIndex !== 0 && config['FromPosition'] !== 'SP' && config['FromPosition'] !== 'DH') {
            if (config['FromPosition'] === 'RP' || config['FromPosition'] === 'SRP') {
                $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Cannot add players from these positions.');
            }
            else if (evt.oldIndex !== 0) {
                $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Only players assigned to a starting position are allowed on the lineup card.');
            }
            else if (isDuplicate) {
                $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Cannot add duplicate player in the Line up card.');
            }
            else if (limitLineupSlot(config)) {
                $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Cannot add more than ' + $scope._lineupCard[config['Position']].length + ' player(s) in this slot.');
            }
            else if (isDuplicateDesignatedHitter()) {
                $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Cannot add more than 1 designated hitter in the lineup.');
            }
            else {
                if (config['FromPosition'] === 'DH') {
                    $scope._lineupCard[config['Position']][0]['IsDesignatedHitter'] = true;
                    $scope.$apply();
                }
                if ($scope._lineupCard[config['Position']].length === 2) {
                    $scope._lineupCard[config['Position']][1]['DesignatedHitterId'] = $scope._lineupCard[config['Position']][0]['PlayerId'];
                    $scope.$apply();
                }
                $(evt.item).css("border-left", "3px solid #FF8C21");
            }
        }

        function handleAddSubstituteCard(evt, config) {
            //console.log('handleAddSubstituteCard');
            var isDuplicate = isDuplicateInLineup(config['Player']['PlayerId']);
            if (isDuplicate) {
                //$scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
                $scope._substituteCard.splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Cannot add duplicate player in the Line up card.');
            }
            //else if ($scope._substituteCard[config['Position']].length > 1) {
            //    $scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
            //    $scope.$apply();
            //    alert('Cannot add more than 1 player in this slot.');
            //}
            else if (config['FromPosition'] === 'DH') {
                //$scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
                $scope._substituteCard.splice(evt.newIndex, 1);
                $scope.$apply();
                alert('Cannot add a designated hitter in the substitute lineup.');
            }
            else {
                //$scope._substituteCard[config['Position']][evt.newIndex].LineUpNumber = config['LineupNumber'];
                $scope._substituteCard[evt.newIndex].LineUpNumber = evt.newIndex + 1;
                $(evt.item).css("border-left", "3px solid #FF8C21");
            }
        }

        function handleFilterLineupCard(evt, config) {
            //console.log('handleFilterLineupCard');
            evt.item.parentNode.removeChild(evt.item);
            $('.tooltip').remove();
            $scope._lineupCard[config['Position']][evt.oldIndex]['DesignatedHitterId'] = 0;
            $scope._lineupCard[config['Position']].splice(evt.oldIndex, 1);
            if ($scope._lineupCard[config['Position']].length === 1 && !$scope._lineupCard[config['Position']][0]['IsDesignatedHitter']) {
                $scope._lineupCard[config['Position']].splice(0, 1);
            }
            $scope.$apply();
            removeLeftBorderInRosterPostion(config['Player']['PositionNumber'], config['Player']['PlayerId']);
        }

        function handleFilterSubstituteCard(evt, config) {
            evt.item.parentNode.removeChild(evt.item);
            $('.tooltip').remove();
            //$scope._substituteCard[config['Position']].splice(evt.oldIndex, 1);
            $scope._substituteCard.splice(evt.oldIndex, 1);
            $scope.$apply();
            removeLeftBorderInRosterPostion(config['Player']['PositionNumber'], config['Player']['PlayerId']);
        }

        //Changes
        function checkDuplicate(pos, playerId) {
            var doopleGangerCount = 0;
            var hasDoopleGanger = false;
            for (var i = 1; i <= 4; i++) {
                if ($scope._rp[pos][pos + i.toString()].length > 0 && $scope._rp[pos][pos + i.toString()][0].PlayerId === playerId) {
                    doopleGangerCount += 1;
                    if (doopleGangerCount > 1) {
                        hasDoopleGanger = true;
                        break;
                    }
                }
            }
            return hasDoopleGanger;
        };

        //Changes
        function primaryPositionRule(playerId, pos, pullType) {
            var allowDrop = true;
            var p = tempPositionAfterExceptions;
            for (var i = 0; i < p.length; i++) {
                if (p[i] !== pos && $scope._rp[p[i]][p[i] + '1'].length > 0 && $scope._rp[p[i]][p[i] + '1'][0].PlayerId === playerId) {
                    if (pullType === 'copy') {
                        allowDrop = false;
                        break;
                    }
                }
            }
            return allowDrop;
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

            //Hitter lineup configurations
            $scope._hitterConfig = function (lineupNumber) {
                var configuration =
                {
                    group: { name: 'hitter', pull: true, put: ['pos', 'hitter', 'substitute'] },
                    animation: 150,
                    sort: false,
                    filter: '.js-remove',
                    onFilter: function (evt, item) {
                        var config = {
                            Position: 'hitter' + $(evt.from).attr('position'),
                            Player: item
                        }
                        handleFilterLineupCard(evt, config);
                    },
                    onAdd: function (item, evt) {
                        //console.log('onAddHitter');
                        var config = {
                            Player: item,
                            Position: 'hitter' + lineupNumber,
                            LineupNumber: lineupNumber,
                            FromPosition: $(evt.from).attr('position')
                        }
                        handleAddLineUpCard(evt, config);
                    }
                };
                return configuration;
            }

            //Substitute configurations
            //$scope._substituteConfig = function (lineupNumber) {
            //    var configuration =
            //    {
            //        group: { name: 'substitute', pull: true, put: ['pos', 'hitter', 'substitute'] },
            //        animation: 150,
            //        sort: false,
            //        filter: '.js-remove',
            //        onFilter: function (evt) {
            //            var config = {
            //                Position: 'substitute' + $(evt.from).attr('position')
            //            }
            //            handleFilterSubstituteCard(evt, config);
            //        },
            //        onAdd: function (item, evt) {
            //            var config = {
            //                Player: item,
            //                Position: 'substitute' + lineupNumber,
            //                LineupNumber: lineupNumber,
            //                FromPosition: $(evt.from).attr('position')
            //            }
            //            handleAddSubstituteCard(evt, config);
            //        }
            //    };
            //    return configuration;
            //}

            $scope._substituteConfig = {
                group: { name: 'substitute', pull: true, put: ['pos', 'hitter'] },
                animation: 150,
                sort: false,
                filter: '.js-remove',
                onFilter: function (evt, item) {
                    var config = {
                        Player: item
                    }
                    handleFilterSubstituteCard(evt, config);
                },
                onAdd: function (item, evt) {
                    var config = {
                        Player: item,
                        FromPosition: $(evt.from).attr('position')
                    }
                    handleAddSubstituteCard(evt, config);
                }
            };

            //Roster position configurations
            $scope._rosterPositionConfig = function (pos, priority) {
                var configuration =
                {
                    group: { name: 'pos', pull: 'clone', put: ['pos', 'available'] },
                    animation: 150,
                    filter: '.js-remove',
                    onFilter: function (evt) {
                        handleFilterPlayer(evt, pos);
                    },
                    onAdd: function (item, evt) {
                        handleAddPlayer(item, evt, pos, priority);
                    },
                    sort: false,
                    onRemove: function (evt) {
                        handleRemovePlayer(evt, pos);
                    },
                    onStart: function (evt) {
                        $('.tooltip').hide();
                    }
                }
                return configuration;
            };
        }

        // Default configs
        configureSortableList();

        //Save Roster section (roster position, lineups)
        $scope._saveRoster = function (type) {

            if (type !== 'SAVE' && type !== 'SUBMIT') {
                return;
            }

            var updateRoster = function (notify) {
                var saveObj = {
                    GameRosterId: eventMetaID,
                    SeasonTeamId: _seasonTeamId,
                    GameRosterName: $scope._gameEvent.EventTitle,
                    RosterStatusType: type,
                    Notify: notify,
                    RosterPositions: [],
                    LineUpCards: []
                };

                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 1; j <= 4; j++) {
                        if ($scope._rp[tempPositions[i]][tempPositions[i] + j.toString()].length === 1) {
                            saveObj.RosterPositions.push(
                                {
                                    PlayerId: $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()][0].PlayerId,
                                    PositionId: global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', tempPositions[i], 'PositionId'),
                                    PriorityId: (j - 1)
                                }
                            );
                        }
                    }
                }

                for (var i = 0; i < lineupCount; i++) {
                    angular.forEach($scope._lineupCard['hitter' + (i + 1).toString()], function (obj, key) {
                        saveObj.LineUpCards.push(
                            {
                                PlayerId: obj.PlayerId,
                                LineUpNumber: i + 1,
                                IsDesignatedHitter: (obj['IsDesignatedHitter'] !== undefined) ? obj['IsDesignatedHitter'] : false,
                                DesignatedHitterId: (obj['DesignatedHitterId'] !== undefined) ? obj['DesignatedHitterId'] : 0,
                                IsSubstitute: false,
                                PositionId: (obj.PositionId !== undefined) ? obj.PositionId : '1'
                            }
                        );
                    });
                }
                //for (var i = 0; i < substituteCount; i++) {
                //    angular.forEach($scope._substituteCard['substitute' + (i + 1)], function (obj, key) {
                //        saveObj.LineUpCards.push(
                //            {
                //                PlayerId: obj.PlayerId,
                //                LineUpNumber: i + 1,
                //                IsDesignatedHitter: false,
                //                DesignatedHitterId: 0,
                //                IsSubstitute: true,
                //                PositionId: (obj.PositionId !== undefined) ? obj.PositionId : '1'
                //            }
                //        );
                //    });
                //}
                angular.forEach($scope._substituteCard, function (obj, key) {
                    saveObj.LineUpCards.push(
                        {
                            PlayerId: obj.PlayerId,
                            LineUpNumber: key + 1,
                            IsDesignatedHitter: false,
                            DesignatedHitterId: 0,
                            IsSubstitute: true,
                            PositionId: (obj.PositionId !== undefined) ? obj.PositionId : '1'
                        }
                    );
                });

                var rosterSize = $scope._roster.length;
                var maxSize = $scope._gameEvent.MaxRosterSize;
                var minSize = $scope._gameEvent.MinRosterSize;

                if (rosterSize >= minSize && rosterSize <= maxSize) {
                    API.post('/organization/SaveGameRoster', JSON.stringify(saveObj), { DefaultSuccessMessage: "Game has been roster approved." }).then(function (data) {
                        if (returnUrl && type === "SUBMIT") {
                            try {
                                localStorage._grEventMetaId = eventMetaID;
                                $location.url(returnUrl);
                            } catch (e) {
                                getGameRosterDetails();
                            }
                        }
                        else {
                            getGameRosterDetails();
                        }
                    });
                }
                else {
                    dialogService
                    .showDialog('Warning', "Roster size does not lie between " + minSize + "(min size) & " + maxSize + "(max size). Are you sure you want to save?")
                    .then(function () {
                        API.post('/organization/SaveGameRoster', JSON.stringify(saveObj), { DefaultSuccessMessage: "Game has been roster approved." }).then(function (data) {
                            if (returnUrl && type === "SUBMIT") {
                                try {

                                    localStorage._grEventMetaId = eventMetaID;
                                    $location.url(returnUrl);
                                } catch (e) {
                                    getGameRosterDetails();
                                }
                            }
                            else {
                                getGameRosterDetails();
                            }
                        });
                    });
                }
            }

            dialogService
            .showDialog('Notification confirmation', 'Do you want to notify the assigned members about this team roster?')
            .then(function () { updateRoster(true); }, function () { updateRoster(false); });
        };

        // Tooltip templates
        $scope._tooltip = function (player) {

            if (player['PlayerPosition'] === undefined || player['PlayerPosition'] === null || player['PlayerPosition'].length === 0) {
                player['PlayerPosition'] = 'N/A';
            }
            if (player['PlayerHitterType'] === undefined || player['PlayerHitterType'] === null || player['PlayerHitterType'].length === 0) {
                player['PlayerHitterType'] = 'N/A';
            }
            var hits = '', throws = '';
            if (player['DominantJSON'] === undefined || player['DominantJSON'] === null || player['DominantJSON'].length === 0) {
                hits = 'R';
                throws = 'R';
            }
            else {
                angular.forEach(player['DominantJSON'], function (obj, key) {
                    if (obj['DominantPlaceName'] == 'Bats') {
                        hits = obj['DominantType'];
                    }
                    else if (obj['DominantPlaceName'] == 'Throws') {
                        throws = obj['DominantType'];
                    }
                });
            }
            if (player['GraduationYear'] === undefined || player['GraduationYear'] === null || player['GraduationYear'].length === 0) {
                player['GraduationYear'] = 'N/A';
            }

            var img = (player["UserProfileImage"] === '' || player["UserProfileImage"] === null) ? (baseURL + '/Content/assets/images/ppn/user.jpg') : player["UserProfileImage"];

            var template = '<div class="tooltip-wrap clearfix"><div class="pull-left toltip-tauko"><img class="img-thumbnail" src="' + img +
                '" alt="" /></div><div class="pull-left toltip-jiu"><span class="tip-span"><b>' + player['UserFullName'] +
                '</b></span><span class="tip-span">Positions: ' + player['PlayerPosition'] + '</span><span class="tip-span">Hits: ' + hits +
                '</span><span class="tip-span"> Throws: ' + throws + '</span><span class="tip-span">Hitter Type: ' + player['PlayerHitterType'] +
                '</span><span class="tip-span"> Graduation: ' + player['GraduationYear'] + '</span></div></div>';

            return {
                title: template,
                checked: true
            };
        };

        $scope._tooltipA = function (player) {
            //console.log(player);
            if (player['PlayerPosition'] === undefined || player['PlayerPosition'] === null || player['PlayerPosition'].length === 0) {
                player['PlayerPosition'] = 'N/A';
            }
            if (player['PlayerHitterType'] === undefined || player['PlayerHitterType'] === null || player['PlayerHitterType'].length === 0) {
                player['PlayerHitterType'] = 'N/A';
            }
            var hits = '', throws = '';
            if (player['DominantJSON'] === undefined || player['DominantJSON'] === null || player['DominantJSON'].length === 0) {
                hits = 'R';
                throws = 'R';
            }
            else {
                angular.forEach(player['DominantJSON'], function (obj, key) {
                    if (obj['DominantPlaceName'] == 'Bats') {
                        hits = obj['DominantType'];
                    }
                    else if (obj['DominantPlaceName'] == 'Throws') {
                        throws = obj['DominantType'];
                    }
                });
            }

            if (player['GraduationYear'] === undefined || player['GraduationYear'] === null || player['GraduationYear'].length === 0) {
                player['GraduationYear'] = 'N/A';
            }
            if (player['PlayerAge'] === undefined) {
                player['PlayerAge'] = 'N/A';
            }

            return {
                title: 'Positions: ' + player['PlayerPosition'] + '<br/>Hits: ' + hits + '<br/>Throws: ' + throws + '<br/>Hitter Type: ' +
                    player['PlayerHitterType'] + '<br/>Graduation: ' + player['GraduationYear'] + '<br/>Age: ' + player['PlayerAge'] + ' yrs',
                checked: true
            };
        };

        $scope._tooltipR = function (player) {
            if (player['PlayerPosition'] === undefined || player['PlayerPosition'] === null || player['PlayerPosition'].length === 0) {
                player['PlayerPosition'] = 'N/A';
            }
            if (player['PlayerHitterType'] === undefined || player['PlayerHitterType'] === null || player['PlayerHitterType'].length === 0) {
                player['PlayerHitterType'] = 'N/A';
            }
            var hits = '', throws = '';
            if (player['DominantJSON'] === undefined || player['DominantJSON'] === null || player['DominantJSON'].length === 0) {
                hits = 'R';
                throws = 'R';
            }
            else {
                angular.forEach(player['DominantJSON'], function (obj, key) {
                    if (obj['DominantPlaceName'] == 'Bats') {
                        hits = obj['DominantType'];
                    }
                    else if (obj['DominantPlaceName'] == 'Throws') {
                        throws = obj['DominantType'];
                    }
                });
            }

            if (player['GraduationYear'] === undefined || player['GraduationYear'] === null || player['GraduationYear'].length === 0) {
                player['GraduationYear'] = 'N/A';
            }

            return {
                title: 'Positions: ' + player['PlayerPosition'] + '<br/>Hits: ' + hits + '<br/>Throws: ' + throws + '<br/>Hitter Type: ' +
                    player['PlayerHitterType'] + '<br/>Graduation: ' + player['GraduationYear'],
                checked: true
            };
        };

        $scope.tooltipContentA = function (player) {
            return $scope._tooltipA(player).title;
        }

        $scope.tooltipContent = function (player) {
            return $scope._tooltip(player).title;
        };

        $scope.printOptions = function () {
            $('#printOptionsModal').modal('show');
        };

        $scope._printGameRoster = function (optionName) {
            if (eventMetaID && _seasonTeamId) {
                window.open(baseURL + '/admin-c#/' + optionName + '?eid=' + eventMetaID + '&sid=' + _seasonTeamId, '_blank');
            }
            else {
                alert('Invalid game event');
            }
        };

        $scope.AC0ModelCloseBtn = function () {
            global.slideModalShow('#AC0Model', '.page-header', 'S');
            $('#AC0Model.popupSlide').attr('size', '');
        };

        $scope.AC0ModelCompExp = function () {
            global.slideModalMinMax('#AC0Model', '.page-header', 'S');
        };

        $scope.HCModelCloseBtn = function () {
            global.slideModalShow('#HCModel', '.page-header', 'S');
            $('#HCModel.popupSlide').attr('size', '');
        };

        $scope.HCModelCompExp = function () {
            global.slideModalMinMax('#HCModel', '.page-header', 'S');
        };

        $scope.AC1ModelCloseBtn = function () {
            global.slideModalShow('#AC1Model', '.page-header', 'S');
            $('#AC0Model.popupSlide').attr('size', '');
        };

        $scope.AC1ModelCompExp = function () {
            global.slideModalMinMax('#AC1Model', '.page-header', 'S');
        };

        $scope.RCModelCloseBtn = function () {
            global.slideModalShow('#RCModel', '.page-header', 'S');
            $('#RCModel.popupSlide').attr('size', '');
        };

        $scope.RCModelCompExp = function () {
            global.slideModalMinMax('#RCModel', '.page-header', 'S');
        };

        $scope.TMModelCloseBtn = function () {
            global.slideModalShow('#TMModel', '.page-header', 'S');
            $('#TMModel.popupSlide').attr('size', '');
        };

        $scope.TMModelCompExp = function () {
            global.slideModalMinMax('#TMModel', '.page-header', 'S');
        };

    }]);
    
})(angular.module('AdminCoachModuleSPA'));