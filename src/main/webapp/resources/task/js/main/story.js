const storyListUrl = '/story/list/data';
const popularStoryListUrl = '/story/popular/main';
const recommendStoryListUrl = '/story/recommend/main';
const newStoryListUrl = '/story/new/main';
const listElement = $('<article class="card"></article>');

const story = {
    init: function () {
        this.getRecommendStory();
        this.getPopularList();
        this.getNewList();
    },

    // 추천글 가져오기 함수
    getRecommendStory: function () {
        const storyThis = this;
        comm.request({
            url: recommendStoryListUrl,
            method: "GET",
            headers: {"Content-type": "application/x-www-form-urlencoded"},
        }, function (data) {
            if (data.code === '0000') {
                const recommendStory = data.recommendStory;
                const img = recommendStory['thumbnailImgPath'] ?
                    $(window.getImgTagStr(recommendStory['thumbnailImgPath'])) :
                    null;

                const $container = $("#recommendStory");
                $container.empty();
                $container.append($('<h2></h2>').text(storyThis.decodeEntities(recommendStory.title || '')));
                $container.append($('<p></p>').text(storyThis.decodeEntities(recommendStory.summary || '')));
                $container.append(
                    $('<a></a>', {
                        href: window.getStoryViewUrl(recommendStory['memberId'], recommendStory['id'])
                    }).text('지금 읽기 →')
                );

                if (img) {
                    $("#recommendStoryImage").replaceWith(img);
                }
            }
        });
    },

    decodeEntities: function (str) {
        if (!str) return '';
        let current = String(str);
        const textarea = document.createElement('textarea');
        for (let i = 0; i < 3; i++) {
            textarea.innerHTML = current;
            const decoded = textarea.value;
            if (decoded === current) break;
            current = decoded;
        }
        return current;
    },

    extractTextSummary: function (obj) {
        if (obj['SUMMARY']) {
            return this.decodeEntities(String(obj['SUMMARY'])).replace(/\s+/g, ' ').trim();
        }
        if (!obj['CONTENTS']) {
            return '';
        }
        const withoutTags = String(obj['CONTENTS'])
            .replace(/<style[^>]*>[\s\S]*?<\/style>/gi, ' ')
            .replace(/<script[^>]*>[\s\S]*?<\/script>/gi, ' ')
            .replace(/<[^>]+>/g, ' ');
        return this.decodeEntities(withoutTags).replace(/\s+/g, ' ').trim();
    },

    buildThumbnail: function (obj, fallbackAlt, idx) {
        if (obj['THUMBNAIL_IMG_PATH'] && typeof window.getImgTagStr === 'function') {
            try {
                const $img = $(window.getImgTagStr(obj['THUMBNAIL_IMG_PATH']));
                if ($img && $img.length > 0) {
                    return $img;
                }
            } catch (e) {
                // 헬퍼 실패 시 일반 img 태그로 폴백
            }
            return $('<img>', {
                src: obj['THUMBNAIL_IMG_PATH'],
                alt: fallbackAlt || this.decodeEntities(obj['TITLE']) || '스토리 썸네일'
            });
        }

        const seed = (obj['ID'] || 0) + '_' + idx;
        return $('<img>', {
            src: 'https://picsum.photos/400/250?random=' + encodeURIComponent(seed),
            alt: fallbackAlt || '스토리 썸네일'
        });
    },

    buildStoryCard: function (obj, idx, fallbackAlt) {
        const $card = listElement.clone(true);
        const title = this.decodeEntities(obj['TITLE'] || '');
        const contents = this.extractTextSummary(obj) || '본문 미리보기가 없습니다.';
        const regName = this.decodeEntities(obj['NICKNAME'] || '');
        const views = Number(obj['VIEW_CNT'] || 0).toLocaleString();
        const comments = Number(obj['COMMENT_CNT'] || 0).toLocaleString();
        const regDate = obj['REG_DATE'] || '';

        const $body = $('<div class="card-body"></div>');
        const $main = $('<div class="card-main"></div>');
        const $title = $('<h3></h3>').text(title);
        const $contents = $('<p class="contents"></p>').text(contents);
        $main.append($title, $contents);

        const metaParts = [
            `👤 ${regName}`,
            `👀 ${views}`,
            `💬 ${comments}`,
            regDate
        ].filter(Boolean);
        const $meta = $('<div class="meta"></div>').text(metaParts.join(' · '));

        $body.append($main, $meta);
        $card.append($body);

        const $thumbWrap = $('<div class="card-thumb"></div>');
        $thumbWrap.append(this.buildThumbnail(obj, fallbackAlt, idx));
        $card.append($thumbWrap);

        const viewUrl = window.getStoryViewUrl(obj['MEMBER_ID'], obj['ID']);
        $card.data(obj);
        $card.css('cursor', 'pointer').on('click', function () {
            if (viewUrl) {
                location.href = viewUrl;
            }
        });

        return $card;
    },

    getPopularList: function () {
        const storyThis = this;
        comm.request({
            url: popularStoryListUrl,
            method: "GET",
            headers: {"Content-type": "application/x-www-form-urlencoded"},
        }, function (data) {
            if (data.code == '0000' && (data['popularStorys'] && data['popularStorys'].length > 0)) {
                const $target = $("#popularStoryList");
                $target.empty();
                data['popularStorys'].forEach(function (obj, idx) {
                    $target.append(storyThis.buildStoryCard(obj, idx, '인기 스토리'));
                });
            }
        });
    },

    getNewList: function () {
        const storyThis = this;
        comm.request({
            url: newStoryListUrl,
            method: "GET",
            headers: {"Content-type": "application/x-www-form-urlencoded"},
        }, function (data) {
            if (data.code == '0000' && (data['newStorys'] && data['newStorys'].length > 0)) {
                const $target = $("#newStoryList");
                $target.empty();
                data['newStorys'].forEach(function (obj, idx) {
                    $target.append(storyThis.buildStoryCard(obj, idx, '최신 스토리'));
                });
            }
        });
    }
};